#!/usr/bin/env bash
# Smart Transcode: Intel Quick Sync (QSV) diagnostics.
#
# Runs a few short ffmpeg Quick Sync encodes inside the Smart Transcode container (or directly on a bare-metal host
# with --host) and writes one text report to send to the developer. It encodes two 2-second test pictures made by
# ffmpeg itself; it never reads your media, never starts, stops or changes a container, and never touches the app's
# data. Its only files in the container are in a temporary folder under /tmp, removed at the end.
#
# Usage:
#   ./diagnose-intel-qsv.sh <container-name> [options]
#   ./diagnose-intel-qsv.sh --host [options]
# Options:
#   --device /dev/dri/renderD129   the Intel render node to test (default: the one ffmpeg picks; /dev/dri/renderD128
#                                  for the VA-API test). Use it when the machine has more than one GPU.
#   --output FILE                  where to write the report (default ./qsv-diagnostics-<timestamp>.txt)
#   --engine docker|podman         the container engine (default: found automatically)
#   --host                         run on this machine, with the ffmpeg on PATH, instead of in a container
#   -h, --help                     this text
# Exit status: 0 when the report was written (whatever the tests found), 2 for a wrong argument, 3 when the
# container cannot be reached, 4 when the report cannot be written.

set -u

SCRIPT_VERSION=1
TEST_TIMEOUT=180
TMP_PREFIX=st-qsvdiag

usage() { sed -n '/^# Usage:/,/^# Exit status/p' "$0" | sed 's/^# \{0,1\}//; /^Exit status/d'; }
die() { echo "diagnose-intel-qsv: $2" >&2; exit "$1"; }

CONTAINER=""
DEVICE=""
OUTPUT=""
ENGINE=""
HOST_MODE=0
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --host) HOST_MODE=1 ;;
    --device|--output|--engine)
      [ $# -ge 2 ] && [ -n "$2" ] || die 2 "$1 needs a value (see --help)"
      case "$1" in --device) DEVICE=$2 ;; --output) OUTPUT=$2 ;; --engine) ENGINE=$2 ;; esac
      shift ;;
    --device=*) DEVICE=${1#*=} ;;
    --output=*) OUTPUT=${1#*=} ;;
    --engine=*) ENGINE=${1#*=} ;;
    -*) die 2 "unknown option: $1 (see --help)" ;;
    *) [ -z "$CONTAINER" ] || die 2 "only one container name is accepted (got '$CONTAINER' and '$1')"
       CONTAINER=$1 ;;
  esac
  shift
done

if [ "$HOST_MODE" = 1 ]; then
  [ -z "$CONTAINER" ] || die 2 "--host runs on this machine: give no container name"
  [ -z "$ENGINE" ] || die 2 "--host and --engine cannot be used together"
else
  [ -n "$CONTAINER" ] || { usage >&2; echo >&2; die 2 "give the container name, for example: $0 smart-transcode"; }
  [[ "$CONTAINER" =~ ^[A-Za-z0-9][A-Za-z0-9_.-]*$ ]] || die 2 "not a valid container name: $CONTAINER"
fi
if [ -n "$DEVICE" ]; then
  [[ "$DEVICE" =~ ^/dev/dri/[A-Za-z0-9_.-]+$ ]] || die 2 "--device must be a node under /dev/dri, for example /dev/dri/renderD129"
fi
case "$ENGINE" in ""|docker|podman) ;; *) die 2 "--engine must be docker or podman" ;; esac

STAMP=$(date -u +%Y%m%d-%H%M%S)
[ -n "$OUTPUT" ] || OUTPUT="./qsv-diagnostics-$STAMP.txt"
OUT_DIR=$(dirname -- "$OUTPUT")
{ [ -d "$OUT_DIR" ] && [ -w "$OUT_DIR" ] && { [ ! -e "$OUTPUT" ] || { [ -f "$OUTPUT" ] && [ -w "$OUTPUT" ]; }; }; } \
  || die 4 "cannot write the report file: $OUTPUT"

WORK=$(mktemp -d 2>/dev/null) || die 4 "cannot create a temporary folder on this machine"
CTMP=""          # the temporary folder in the container (or on the host with --host)
EXEC_USER=""     # the user the tests run as in the container (the app's user when it exists)

# ---------------------------------------------------------------------------------------------------------------
# Running commands in the container (or here with --host). The script is a sh script; extra arguments are $1...
# ---------------------------------------------------------------------------------------------------------------
target_sh() {
  local script=$1; shift
  if [ "$HOST_MODE" = 1 ]; then
    sh -c "$script" sh "$@" </dev/null
  elif [ -n "$EXEC_USER" ]; then
    "$ENGINE" exec -u "$EXEC_USER" "$CONTAINER" sh -c "$script" sh "$@" </dev/null
  else
    "$ENGINE" exec "$CONTAINER" sh -c "$script" sh "$@" </dev/null
  fi
}

remove_ctmp() {   # removes the temporary folder in the target; only ever this script's own /tmp/st-qsvdiag.XXXXXX
  [ -n "$CTMP" ] || return 0
  local dir=$CTMP
  CTMP=""
  target_sh 'case "$1" in /tmp/'"$TMP_PREFIX"'.*) rm -rf -- "$1" ;; *) exit 1 ;; esac; [ ! -e "$1" ]' "$dir" >/dev/null 2>&1 && return 0
  echo "diagnose-intel-qsv: could not remove the temporary folder $dir; remove it by hand" >&2
  return 1
}
cleanup() {
  remove_ctmp
  [ -n "$WORK" ] && rm -rf -- "$WORK"
}
trap cleanup EXIT
trap 'exit 130' INT TERM

# ---------------------------------------------------------------------------------------------------------------
# The container: engine, existence, running, exec.
# ---------------------------------------------------------------------------------------------------------------
inspect_running() {   # prints true/false; returns the engine's status; the engine's message in $WORK/inspect.err
  "$1" inspect --type container -f '{{.State.Running}}' "$CONTAINER" 2>"$WORK/inspect.err"
}

if [ "$HOST_MODE" = 0 ]; then
  if [ -z "$ENGINE" ]; then
    candidates=""
    command -v docker >/dev/null 2>&1 && candidates="docker"
    command -v podman >/dev/null 2>&1 && candidates="$candidates podman"
    [ -n "$candidates" ] || die 3 "neither docker nor podman was found on PATH. Run this on the machine that runs the container (or use --host on a bare-metal install)."
  else
    command -v "$ENGINE" >/dev/null 2>&1 || die 3 "$ENGINE was not found on PATH"
    candidates=$ENGINE
  fi
  running=""; last_err=""; missing_in=""
  for e in $candidates; do
    if out=$(inspect_running "$e"); then
      ENGINE=$e; running=$out; break
    fi
    err=$(head -n 3 "$WORK/inspect.err")
    if printf '%s' "$err" | grep -qiE 'no such (container|object)|not found|no container with'; then
      missing_in="$missing_in $e"
    else
      last_err="$e: $err"
    fi
  done
  if [ -z "$running" ]; then
    if [ -n "$last_err" ]; then
      die 3 "cannot talk to the container engine ($last_err). Is it running, and may this user use it? Try again with sudo, or add your user to the docker group."
    fi
    die 3 "no container named '$CONTAINER' (looked in:$missing_in). List the containers with: ${ENGINE:-docker} ps -a"
  fi
  [ "$running" = "true" ] || die 3 "the container '$CONTAINER' exists but is not running. Start it first (this script never starts or stops containers)."
  "$ENGINE" exec "$CONTAINER" true </dev/null >/dev/null 2>"$WORK/exec.err" \
    || die 3 "cannot run commands in '$CONTAINER' with $ENGINE exec: $(head -n 3 "$WORK/exec.err")"
  # Run the tests as the app's own user when the image has one (the Smart Transcode image: transcode), so the
  # device permissions are the ones the app has.
  if "$ENGINE" exec "$CONTAINER" id transcode </dev/null >/dev/null 2>&1; then EXEC_USER=transcode; fi
fi

target_sh 'command -v ffmpeg >/dev/null 2>&1' \
  || die 3 "ffmpeg was not found on PATH $( [ "$HOST_MODE" = 1 ] && echo "on this machine" || echo "in the container '$CONTAINER'")."

CTMP=$(target_sh 'umask 077; mktemp -d "/tmp/$1.XXXXXX"' "$TMP_PREFIX" 2>/dev/null | tail -n 1)
case "$CTMP" in /tmp/"$TMP_PREFIX".*) ;; *) CTMP=""; die 3 "could not create a temporary folder under /tmp $( [ "$HOST_MODE" = 1 ] || echo "in the container")" ;; esac

# ---------------------------------------------------------------------------------------------------------------
# Report helpers
# ---------------------------------------------------------------------------------------------------------------
ENV_FILE="$WORK/env.txt"
TESTS_FILE="$WORK/tests.txt"
SUMMARY_FILE="$WORK/summary.txt"
: > "$ENV_FILE"; : > "$TESTS_FILE"; : > "$SUMMARY_FILE"

section() { printf '\n----- %s -----\n' "$1" >> "$ENV_FILE"; }
# Image names can start with a private registry host: keep only the repository and tag.
strip_registry() {
  local first=${1%%/*}
  if [ "$first" != "$1" ] && { [[ "$first" == *.* ]] || [[ "$first" == *:* ]] || [ "$first" = localhost ]; }; then
    printf '<registry>/%s' "${1#*/}"
  else
    printf '%s' "$1"
  fi
}
# Runs a probe in the target and appends its output (stdout and stderr, at most $3 lines) to the report; further
# arguments are passed to the probe's script as $1...
probe() {
  local title=$1 script=$2 lines=${3:-60} out rc
  shift 2; [ $# -eq 0 ] || shift
  section "$title"
  out=$(target_sh "$script" "$@" 2>&1); rc=$?
  if [ -n "$out" ]; then printf '%s\n' "$out" | head -n "$lines" >> "$ENV_FILE"; fi
  [ "$rc" = 0 ] || printf '(exit code %s)\n' "$rc" >> "$ENV_FILE"
}
local_probe() {
  local title=$1 lines=$2; shift 2
  local out rc
  section "$title"
  out=$("$@" 2>&1); rc=$?
  if [ -n "$out" ]; then printf '%s\n' "$out" | head -n "$lines" >> "$ENV_FILE"; fi
  [ "$rc" = 0 ] || printf '(exit code %s)\n' "$rc" >> "$ENV_FILE"
}

# ---------------------------------------------------------------------------------------------------------------
# Environment
# ---------------------------------------------------------------------------------------------------------------
echo "Collecting system information..."
section "Where the tests ran"
if [ "$HOST_MODE" = 1 ]; then
  echo "Mode: --host (directly on this machine, ffmpeg from PATH, as the user running this script)" >> "$ENV_FILE"
else
  {
    echo "Mode: container, through $ENGINE exec"
    ver=$("$ENGINE" version --format '{{.Server.Version}}' 2>/dev/null | head -n 1)
    case "$ver" in ""|"<no value>") ver=$("$ENGINE" version --format '{{.Client.Version}}' 2>/dev/null | head -n 1) ;; esac
    echo "Engine version: ${ver:-unknown}"
    if [ -n "$EXEC_USER" ]; then echo "Tests run as: $EXEC_USER"; else echo "Tests run as: the default user of the container"; fi
    img=$("$ENGINE" inspect --type container -f '{{.Config.Image}}' "$CONTAINER" 2>/dev/null | head -n 1)
    echo "Image: $(strip_registry "${img:-unknown}")"
    echo "Image id: $("$ENGINE" inspect --type container -f '{{.Image}}' "$CONTAINER" 2>/dev/null | head -n 1 | cut -c1-80)"
    echo "Image version label: $("$ENGINE" inspect --type container -f '{{index .Config.Labels "org.opencontainers.image.version"}}' "$CONTAINER" 2>/dev/null | head -n 1)"
    devs=$("$ENGINE" inspect --type container -f '{{range .HostConfig.Devices}}{{.PathOnHost}}->{{.PathInContainer}} {{end}}' "$CONTAINER" 2>/dev/null | head -n 1)
    case "$devs" in
      *"/dev/dri"*) echo "Started with devices: $devs" ;;
      *[!\ ]*) echo "Started with devices: $devs (no /dev/dri device)" ;;
      *) echo "Started with devices: none (no /dev/dri device; a privileged container or a bind mount may still show it)" ;;
    esac
    echo "Privileged: $("$ENGINE" inspect --type container -f '{{.HostConfig.Privileged}}' "$CONTAINER" 2>/dev/null | head -n 1)"
  } >> "$ENV_FILE"
fi
if [ -n "$DEVICE" ]; then echo "Device asked for: $DEVICE" >> "$ENV_FILE"; else echo "Device asked for: none (ffmpeg's default)" >> "$ENV_FILE"; fi
probe "App version (/app/VERSION)" 'cat /app/VERSION 2>/dev/null || echo "not found (not the Smart Transcode image, or a bare-metal host)"' 3
probe "Kernel (uname -r)" 'uname -r' 2
probe "ffmpeg -version (first line)" 'ffmpeg -hide_banner -version 2>&1 | head -n 1' 2
probe "ffmpeg -hwaccels" 'ffmpeg -hide_banner -hwaccels 2>&1' 20
probe "ffmpeg -h encoder=h264_qsv (first 60 lines)" 'ffmpeg -hide_banner -h encoder=h264_qsv 2>&1 | head -n 60' 60
probe "/dev/dri" 'ls -l /dev/dri /dev/dri/by-path 2>&1' 40
probe "Access to the render node" '
dev=$1
id 2>/dev/null | sed "s/ context=.*//; s/^/user: /"
if [ -e "$dev" ]; then
  if [ -r "$dev" ] && [ -w "$dev" ]; then echo "$dev: readable and writable"; else echo "$dev: NOT readable and writable by this user"; fi
else echo "$dev: does not exist"; fi' 10 "${DEVICE:-/dev/dri/renderD128}"
probe "Selected environment variables (only these names)" '
for v in LIBVA_DRIVER_NAME LIBVA_DRIVERS_PATH LIBVA_MESSAGING_LEVEL ONEVPL_SEARCH_PATH SMART_TRANSCODE_VAAPI_DEVICE SMART_TRANSCODE_EXTRA_PACKAGES; do
  eval "val=\${$v-}"
  if [ -n "$val" ]; then echo "$v=$val"; else echo "$v is not set"; fi
done' 10
probe "vainfo" '
dev=$1
command -v vainfo >/dev/null 2>&1 || { echo "vainfo is not installed"; exit 0; }
vainfo --display drm --device "$dev" 2>&1 || { echo "(trying vainfo without options)"; vainfo 2>&1; }' 80 "${DEVICE:-/dev/dri/renderD128}"
if [ "$HOST_MODE" = 0 ]; then
  local_probe "Host kernel (uname -r)" 2 uname -r
  local_probe "Host /dev/dri" 40 ls -l /dev/dri
fi
section "Host graphics devices (lspci)"
if command -v lspci >/dev/null 2>&1; then
  { lspci 2>/dev/null | grep -i -E 'vga|display' || echo "no VGA or display device listed"; } | head -n 10 >> "$ENV_FILE"
else
  echo "lspci is not installed on the host" >> "$ENV_FILE"
fi

# ---------------------------------------------------------------------------------------------------------------
# Tests
# ---------------------------------------------------------------------------------------------------------------
FF="ffmpeg -hide_banner -loglevel verbose -y"
if [ -n "$DEVICE" ]; then
  QSV_DEV="-init_hw_device qsv=qs:$DEVICE"
  HWDEC="$QSV_DEV -hwaccel qsv -hwaccel_device qs"
  QS_INIT="-init_hw_device qsv=qs:$DEVICE"
  HWACC="-hwaccel qsv -hwaccel_device qs"
  VA_DEV=$DEVICE
else
  QSV_DEV=""
  HWDEC="-hwaccel qsv"
  QS_INIT="-init_hw_device qsv=qs"
  HWACC="-hwaccel qsv"
  VA_DEV=/dev/dri/renderD128
fi
PAD='split[a][b];[b]crop=iw:8:0:ih-8,vflip[m];[a][m]vstack'

# Runs one command in the temporary folder: stderr to a log, then prints the log's last 40 lines and the results.
RUN_ONE='cd "$1" || { echo "__RC__=125"; exit 0; }
out=$2; log=$3; cmd=$4; limit=$5; keep=$6
rm -f -- "$out" "$log"
if command -v timeout >/dev/null 2>&1; then to="timeout $limit"; else to=""; fi
$to sh -c "$cmd" </dev/null >/dev/null 2>"$log"
rc=$?
size=0
[ -s "$out" ] && size=$(wc -c < "$out")
tr "\r" "\n" < "$log" | sed "/^[[:space:]]*$/d" | tail -n 40
[ "$keep" = 1 ] || rm -f -- "$out"
rm -f -- "$log"
echo "__RC__=$rc"
echo "__SIZE__=$size"'

PASSES=0; FAILS=0
run_test() {   # id, title, output file, command, keep the output (1: the test clips, which show fewer lines)
  local id=$1 title=$2 out=$3 cmd=$4 keep=${5:-0} lines=40 raw rc size verdict start secs note=""
  echo "Test $id: $title..."
  start=$(date +%s)
  raw=$(target_sh "$RUN_ONE" "$CTMP" "$out" "$id.log" "$cmd" "$TEST_TIMEOUT" "$keep" 2>&1)
  secs=$(( $(date +%s) - start ))
  rc=$(printf '%s\n' "$raw" | sed -n 's/^__RC__=//p' | tail -n 1)
  size=$(printf '%s\n' "$raw" | sed -n 's/^__SIZE__=//p' | tail -n 1 | tr -d ' ')
  if [ -z "$rc" ]; then rc="none"; note="the command could not be run in the target"; fi
  [[ "$size" =~ ^[0-9]+$ ]] || size=0
  if [ "$rc" = 0 ] && [ "$size" -gt 0 ]; then
    verdict=PASS; PASSES=$((PASSES + 1))
  else
    verdict=FAIL; FAILS=$((FAILS + 1))
    [ "$rc" = 124 ] && note="stopped after ${TEST_TIMEOUT} s (timeout)"
    [ "$rc" = 0 ] && note="exit code 0 but no output file"
  fi
  printf '%-4s %-4s  %s\n' "$verdict" "$id" "$title" >> "$SUMMARY_FILE"
  {
    printf '\n===== Test %s: %s =====\n' "$id" "$title"
    printf 'Result: %s\n' "$verdict"
    printf 'Command: %s\n' "$cmd"
    printf 'Exit code: %s\n' "$rc"
    printf 'Output size: %s bytes\n' "$size"
    printf 'Time: %s s\n' "$secs"
    [ -z "$note" ] || printf 'Note: %s\n' "$note"
    [ "$keep" = 1 ] && [ "$verdict" = PASS ] && lines=5
    printf -- '--- last %s lines of ffmpeg stderr ---\n' "$lines"
    printf '%s\n' "$raw" | grep -v -E '^__(RC|SIZE)__=' | tail -n "$lines"
  } >> "$TESTS_FILE"
  echo "  $verdict"
}

echo "Creating the two test clips (2 s, libx264)..."
run_test S1 "Test clip 1920x1088 (libx264, CPU)" c1088.mkv \
  "$FF -f lavfi -i testsrc2=size=1920x1088:rate=25 -t 2 -c:v libx264 -pix_fmt yuv420p c1088.mkv" 1
run_test S2 "Test clip 1920x1080 (libx264, CPU)" c1080.mkv \
  "$FF -f lavfi -i testsrc2=size=1920x1080:rate=25 -t 2 -c:v libx264 -pix_fmt yuv420p c1080.mkv" 1
run_test A "H.264 exact size (1920x1088), QSV decode, h264_qsv" a.mkv \
  "$FF $HWDEC -i c1088.mkv -c:v h264_qsv -global_quality 23 -pix_fmt nv12 a.mkv"
run_test B "A with -low_power 1" b.mkv \
  "$FF $HWDEC -i c1088.mkv -c:v h264_qsv -low_power 1 -global_quality 23 -pix_fmt nv12 b.mkv"
run_test C "H.264, no hardware decode, fixed quality (-q:v)" c.mkv \
  "$FF${QSV_DEV:+ $QSV_DEV} -i c1088.mkv -c:v h264_qsv -q:v 23 c.mkv"
run_test D "HEVC, 1080 rows padded to 1088 (what the app runs)" d.mkv \
  "$FF $QS_INIT -filter_hw_device qs $HWACC -i c1080.mkv -vf \"$PAD,format=nv12,hwupload=extra_hw_frames=64\" -c:v hevc_qsv -global_quality 24 -bsf:v:0 hevc_metadata=crop_bottom=8 d.mkv"
run_test E "D with a VA-API parent device ($VA_DEV)" e.mkv \
  "$FF -init_hw_device vaapi=va:$VA_DEV -init_hw_device qsv=qs@va -filter_hw_device qs $HWACC -i c1080.mkv -vf \"$PAD,format=nv12,hwupload=extra_hw_frames=64,format=qsv\" -c:v hevc_qsv -global_quality 24 -bsf:v:0 hevc_metadata=crop_bottom=8 e.mkv"
run_test F "D without hwupload (frames in system memory)" f.mkv \
  "$FF${QSV_DEV:+ $QSV_DEV} $HWACC -i c1080.mkv -vf \"$PAD,format=nv12\" -c:v hevc_qsv -global_quality 24 -bsf:v:0 hevc_metadata=crop_bottom=8 f.mkv"
run_test G "HEVC exact size (1920x1088) control" g.mkv \
  "$FF $HWDEC -i c1088.mkv -c:v hevc_qsv -global_quality 24 g.mkv"

# ---------------------------------------------------------------------------------------------------------------
# The report
# ---------------------------------------------------------------------------------------------------------------
cleanup_ok=yes
remove_ctmp || cleanup_ok=no

{
  echo "Smart Transcode - Intel Quick Sync (QSV) diagnostics"
  echo "Created: $(date -u '+%Y-%m-%d %H:%M:%S') UTC    Script version: $SCRIPT_VERSION"
  echo
  echo "What this file contains: the result, command, exit code and last 40 lines of ffmpeg's messages of each"
  echo "test encode (two 2-second test pictures made by ffmpeg, not your media); the image name, tag, id and version"
  echo "label of the container, the devices it was started with, and the container engine's version; the app"
  echo "version; ffmpeg's version, hardware accelerations and h264_qsv options; vainfo; the /dev/dri listing and"
  echo "whether the test user can open the render node; the kernel version; the graphics devices from lspci; and"
  echo "the values of these environment variables only: LIBVA_DRIVER_NAME, LIBVA_DRIVERS_PATH, LIBVA_MESSAGING_LEVEL,"
  echo "ONEVPL_SEARCH_PATH, SMART_TRANSCODE_VAAPI_DEVICE, SMART_TRANSCODE_EXTRA_PACKAGES."
  echo "What it does not contain: other environment variables, passwords or keys, media file names or paths, host"
  echo "names, IP addresses, the container name, or a private registry's address (shown as <registry>)."
  echo
  echo "===== Summary: $PASSES passed, $FAILS failed ====="
  cat "$SUMMARY_FILE"
  echo "Temporary files removed: $cleanup_ok"
  echo
  echo "===== System ====="
  cat "$ENV_FILE"
  echo
  echo "===== Tests ====="
  echo "PASS: ffmpeg exited with 0 and wrote a non-empty file. S1 and S2 make the test clips on the CPU."
  cat "$TESTS_FILE"
  echo
  echo "===== Send this file ====="
  echo "Please send this whole file, unchanged, on the support page (https://smart-transcode.aarondyck.ca/support)"
  echo "or attach it to your GitHub issue. Read it first if you like: it is plain text."
} > "$OUTPUT" || die 4 "cannot write the report file: $OUTPUT"

echo
echo "Summary: $PASSES passed, $FAILS failed"
cat "$SUMMARY_FILE"
echo
echo "Report written to: $OUTPUT"
echo "Please send this file (see the end of the file for where)."
exit 0
