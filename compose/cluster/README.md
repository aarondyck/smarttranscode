# Smart Transcode cluster in Docker: compose files

> **Experimental.** Clustering is off unless you switch it on and may change between releases. Back up the config
> folder of every node before you create, join, leave or remove a node. Full reference: the Clustering page of the
> documentation, https://smart-transcode.aarondyck.ca/docs/clustering (in the source: `docs/clustering.md`).

A cluster is several Smart Transcode installations working as one. Each node is its own container, on its own host,
with its own database and web page; the nodes exchange the library, history, settings and the job queue directly.

## Files

| File | Use |
| --- | --- |
| `docker-compose.cluster.cpu.yml` | A cluster node without a GPU (libx265). |
| `docker-compose.cluster.nvidia.yml` | A cluster node with an NVIDIA GPU (NVENC). |
| `docker-compose.cluster.amd.yml` | A cluster node with an AMD GPU (VA-API). |
| `docker-compose.cluster.intel.yml` | A cluster node with an Intel GPU (Quick Sync / VA-API). |
| `.env.example` | Settings for the four files above and `shared-media.yml`. Copy to `.env` on each node. |
| `node-a.yml`, `node-b.yml` | Worked two-node example with fixed example values (no `.env`). |
| `shared-media.yml` | The same file on every node: Docker mounts one NFS share at the same path on each node. |

Each node uses one file. The nodes of a cluster may have different GPU kinds. Lines marked `CLUSTER` in a file are
the lines that differ from the single-node files one folder up (`../docker-compose.<gpu>.yml`).

## What a cluster node needs

| Need | How these files do it |
| --- | --- |
| `SMART_TRANSCODE_CLUSTER=1` | Set in `environment:` as `"1"`. Any other value (or none) leaves clustering off. |
| The cluster packages (`cryptography`, `noiseprotocol`) | Already in the published image (1.09 and later). Nothing to install. |
| The same release on every node | The image tag is pinned. The per-GPU files refuse to start without `SMART_TRANSCODE_TAG`; never use `latest`. A join between two releases is refused. |
| Its own persistent data folder | `/config`: database, logs, and `cluster/` (node key `cluster/node.key`, snapshots, `cluster/backups/`). One folder per node. |
| An address the other nodes can reach | The web port published on the host. The node's address is `http://<host LAN IP or DNS name>:<host port>`. |
| The same media | Every node must read the same files. Same container path on every node is simplest; a different path is mapped per node in the web page. |
| Clocks within a minute | The container uses the host clock. Keep NTP running on every host. |
| No automatic updates | A Watchtower opt-out label is set. Also turn off Unraid auto-update and any other updater for these containers. |

### Addresses and networking

- The other nodes call this node through the same web server as the page, on the paths `/cluster/v1/rpc` and
  `/cluster/v1/pair`. Traffic is encrypted and authenticated by the app itself (no login and no API key involved), so
  plain `http://` on a LAN is fine.
- Each node needs an address that **every other node** can reach, in both directions. With Docker's default bridge
  network that is the **host's** IP address or DNS name and the **host** port from `ports:`, for example
  `http://192.168.1.10:8080`. Do not enter the container's own address (`172.17.x.x`), the container port when it
  differs from the host port, `localhost`, or the compose service name: other hosts cannot reach those.
- Up to five addresses per node, one per line in the web page. Each is `http://` or `https://`, an IPv4 address or a
  DNS name, an optional port and an optional path (for a reverse proxy prefix). IPv6 addresses are refused.
- Open the port in each host's firewall for the other nodes (for example
  `sudo firewall-cmd --permanent --add-port=8080/tcp && sudo firewall-cmd --reload`, or `sudo ufw allow 8080/tcp`).
- Allowed host names apply to node traffic too. If a node's address uses a DNS name (`http://node-a.lan:8080`) and
  that node lists any allowed host names (`ALLOWED_HOSTS`, or Settings > Security > Allowed host names), the name must
  be in the list, or its peers are refused with HTTP 400. IP addresses always work.
- A reverse proxy in front of a node works (see https://smart-transcode.aarondyck.ca/docs/reverse-proxy#cluster-nodes,
  or "Cluster nodes behind a proxy" in `docs/reverse-proxy.md`). Peers do not
  follow redirects: give the final `https://` address, not an `http://` one that redirects. For a self-signed
  certificate, set `SMART_TRANSCODE_CLUSTER_TLS_VERIFY: "0"` on the nodes that call it (commented out in the files).
- Choose addresses that do not change (a DHCP reservation or a DNS name, and a fixed host port). To change a node's
  addresses after it has joined, see [Changing an address](#changing-an-address).
- `network_mode: host` also works; the port is then always 8080 (`ports:` is ignored).

### Media paths

Every node must see the same files, usually one NAS share mounted on each host (NFS or SMB). The app identifies a
cluster root by its own ID, not by its path, and each node maps each cluster root to one of its own root folders
(Settings > Nodes > Root folders). With the same path inside every container, the mapping is the same folder name on
every node. In the worked example node A's host mounts the share at `/mnt/media` and node B's host at `/media/nas`,
and both containers see it at `/mnt/media`.

With shared files, PUID and PGID must be the owner numbers of the files on the share, the same on every node.

### Clocks

A node warns when another node's clock is more than 60 seconds away and refuses requests from a node more than
five minutes away. `TZ` only changes the time shown in the logs. Check each host:

```bash
timedatectl            # "System clock synchronized: yes"
```

## Worked example: two nodes

| | Node A | Node B |
| --- | --- | --- |
| Host | 192.168.1.10, `node-a.lan` | 192.168.1.20, `node-b.lan` |
| Compose file | `node-a.yml` | `node-b.yml` |
| Data folder (host) | `/srv/appdata/smart-transcode-node-a` | `/srv/appdata/smart-transcode-node-b` |
| Media (host -> container) | `/mnt/media` -> `/mnt/media` | `/media/nas` -> `/mnt/media` |
| Web page | `http://192.168.1.10:8080` | `http://192.168.1.20:8080` |

Change the example values in the files to yours. With the per-GPU files, the same values go into each node's `.env`
(`WEB_PORT`, `CONFIG_DIR`, `MEDIA_DIR`, `ALLOWED_HOSTS`, `SMART_TRANSCODE_TAG`).

### 1. Start both nodes

On node A's host, in the folder with `node-a.yml`:

```bash
sudo mkdir -p /srv/appdata/smart-transcode-node-a
docker compose -f node-a.yml up -d
docker compose -f node-a.yml logs --tail 20 smart-transcode     # the [entrypoint] line shows 1.12 and the PUID/PGID
```

On node B's host, the same with `node-b.yml` and `/srv/appdata/smart-transcode-node-b`.

Check from each host that the other node answers (any JSON reply is fine; "connection refused" or a timeout means a
port or firewall problem):

```bash
curl -sS http://192.168.1.20:8080/api/auth/me     # from node A's host
curl -sS http://192.168.1.10:8080/api/auth/me     # from node B's host
```

Open each web page. **Settings > Nodes** is shown when clustering is on (1.09 and later). If it shows "Clustering
needs the cluster packages; see the log", the image lacks the packages; the published images include them, so this
only happens with an image built another way.

### 2. Root folders on node A

On node A, add the root folders in Settings > General with their paths inside the container, for example
`/mnt/media/tv` and `/mnt/media/movies`. Creating the cluster makes each of these a cluster root. (A folder added
later becomes a cluster root with **Add to cluster** in Settings > Nodes > Root folders.)

### 3. Create the cluster on node A

Node A, **Settings > Nodes > Create a cluster**:

| Field | Example value |
| --- | --- |
| Cluster name | `node-a` (this release shows this text as node A's name in the Nodes table, so give the name you want for node A) |
| This node's addresses (one per line) | `http://192.168.1.10:8080`<br>`http://node-a.lan:8080` |

Choose **Create cluster**. Node A is now the only member, the settings owner and the scan node.

### 4. Create a join code on node A

Node A, **Settings > Nodes > Add a node > Create join code**, then **Copy**. The code starts with `STJ1-`, works once
and is valid for 10 minutes. A new code replaces the previous one; five wrong tries end the code.

### 5. Join from node B

Make a backup of node B's data folder first if it holds data you want to keep. Node B,
**Settings > Nodes > Join a cluster**:

| Field | Example value |
| --- | --- |
| Address of a member node | `http://192.168.1.10:8080` |
| Join code | the `STJ1-...` code from step 4 |
| This node's name | `node-b` |
| This node's addresses (one per line) | `http://192.168.1.20:8080`<br>`http://node-b.lan:8080` |
| Data | **Replace** for a new node (its library, history and shared settings are replaced by the cluster's; logins and local settings are kept). **Merge** keeps its rows and loads the cluster's alongside. |

Choose **Join cluster**. Node B first saves `/config/cluster/backups/before-join-<time>.db`. If the join fails, it
shows "Join failed; this node is unchanged".

### 6. Map the root folders on node B

On node B, add the same root folders in Settings > General (`/mnt/media/tv`, `/mnt/media/movies`). Then in
**Settings > Nodes > Root folders**, choose node B's folder in the **This node** column for each cluster root. A root
that is not mapped on a node is not shown there, and that node does not scan or convert its files.

### 7. Verify

- Settings > Nodes on either node lists both nodes as online, with the same release in the **Release** column.
- The **Mounted on** column of Root folders lists both nodes for each root.
- From the command line, on either host:

  ```bash
  docker compose -f node-b.yml exec smart-transcode python -m app.cluster.upgrade_cli status
  ```

  ```text
  Node: node-b (5bdd4426...)
  Settings owner: a444bf05...
  Cluster packages: importable
  Members:
    node-b  release 1.12  this node
    node-a  release 1.12  online (settings owner)
  ```

  Exit code 0 is a member, 3 not a member, 4 no cluster data yet.
- With two nodes the status shows "With two nodes there is no scan failover; a third node enables it". That is
  expected. "<name> is not reachable" for more than a minute means that address cannot be reached from this node.

Send work with **Send to nodes** on the Video tab. Only video is sent to the cluster; automation queues stay on their
node unless the automation switch in the Nodes tab is on.

## Adding a third node

Repeat steps 1, 4, 5 and 6 with a third file (a copy of `node-b.yml` with node C's values, its own data folder and
`name: smart-transcode-node-c`). Three or more members give automatic scan failover.

## Leaving, and switching clustering off

1. On the node that leaves: **Settings > Nodes > Leave cluster (keep data)**, type `LEAVE`. The settings owner must
   first choose an online member as the new owner (in the same dialog). The node keeps its library, history and
   settings and drops its cluster data. When the second-to-last node leaves, the cluster ends on the node that is left.
2. To switch clustering off on that node, delete the `SMART_TRANSCODE_CLUSTER: "1"` line and recreate the container:

   ```bash
   docker compose -f node-b.yml up -d
   ```

   The Nodes tab disappears. Whatever is still in `/config/cluster` stays on disk. Leave first: a member that only
   switches clustering off stays listed as an offline member on the other nodes until the settings owner removes it.

A node that is gone for good is removed by the settings owner (**Remove** on its row).

## Upgrading

All nodes of a cluster must run the same release; mixed releases are only for the time of an upgrade.

- Upgrade **one node at a time**, the **settings owner last** (shown in Settings > Nodes and by `status`).
- Back up each node's data folder first.
- Do not change settings until every node runs the new release.
- Never let an automatic updater (Watchtower, Unraid auto-update) upgrade a cluster node.

From 1.11, **Settings > Nodes > Upgrade this node** (admins) prepares the node and shows the commands to run. Its
commands name `docker-compose.<gpu>.yml`; use your file instead (for example `-f node-b.yml` or
`-f docker-compose.cluster.nvidia.yml`). The same steps by hand, for node B going to release `<new>`:

```bash
# 1. Pin the new release: in node-b.yml change the image tag to <new>
#    (per-GPU files: SMART_TRANSCODE_TAG=<new> in .env). Then pull; the running node is not affected.
docker compose -f node-b.yml pull

# 2. Stop taking new work and wait for the files converting now (current), or the whole queue (queue), or not at all (now).
#    Use "enter" on a node running 1.10 or later; on 1.09 use "wait --in-flight current" with "run --rm --no-deps" instead of "exec".
docker compose -f node-b.yml exec smart-transcode python -m app.cluster.upgrade_cli enter --in-flight current

# 3. Stop the node, hand its cluster work back, tell the other members.
docker compose -f node-b.yml stop smart-transcode
docker compose -f node-b.yml run --rm --no-deps smart-transcode python -m app.cluster.upgrade_cli prepare --confirm-stopped
docker compose -f node-b.yml run --rm --no-deps smart-transcode python -m app.cluster.upgrade_cli notify

# 4. Start the new release and check it is back in the cluster (up to 2 minutes).
docker compose -f node-b.yml up -d
docker compose -f node-b.yml exec smart-transcode python -m app.cluster.upgrade_cli verify --expect-release <new> --wait 120
```

Go to the next node only when `verify` reports the node verified. To roll a node back, put the previous tag back and
run `up -d`. If a node does not come back, see "A node that does not come back" on the Clustering page.

## Changing an address

If a node's host IP or host port changes, the other nodes can no longer reach it. Open the web page of that node itself
(at its new address), go to **Settings > Nodes** and choose **Edit name and addresses** on its own row (marked *this
node*; from 1.11, for users with the Users and security permission). Change the addresses, one per line, and choose
**Save**. The same change can be made through the API on that node, as an admin (the `/api/cluster/` routes need the
Users and security permission, which API keys never have). With authentication off, or from a trusted network:

```bash
# On the node whose address changed; the node id is in Settings > Nodes or in "upgrade_cli status".
curl -sS -X PUT -H 'Content-Type: application/json' http://192.168.1.20:8080/api/cluster/nodes/<node id> \
  -d '{"addresses": ["http://192.168.1.21:8080", "http://node-b.lan:8080"]}'
```

The node sends the change to the others. Keeping a DNS name in every node's address list avoids this.

## Unraid

The Unraid template does not set clustering. In the container's settings (Advanced View):

- **Repository**: a pinned tag, for example `aarondyck/smart-transcode:1.12`, the same on every node.
- **Add another Path, Port, Variable** > Variable: key `SMART_TRANSCODE_CLUSTER`, value `1`.
- The node's address is the Unraid server's IP and the **Web UI port** (for example `http://192.168.1.30:8080`).
- The template maps media to `/media` inside the container. Use the same container path on every node, or map the
  roots per node.
- Exclude the container from automatic updates (CA Auto Update Applications).

Not tested on an Unraid server.

## Podman

The compose files work with `podman compose` (Podman 4.4 or newer; images need the full name
`docker.io/aarondyck/smart-transcode`). For rootless Podman, `PUID`/`PGID` are not used (see the Podman page): add
`user: "<uid>:<gid>"` and `userns_mode: keep-id` to the service as described there. A rootless container cannot publish
ports below 1024. For Quadlet, add `Environment=SMART_TRANSCODE_CLUSTER=1`, pin the tag in `Image=`, and do not add
`AutoUpdate=registry`. Open the port in firewalld (`firewall-cmd --permanent --add-port=8080/tcp`).

Not tested with Podman as a cluster.
