#import "lib.typ": *

#show: project.with()

#slide[
  #set page(header: none, footer: none, margin: 3em)

 
  #text(size: 1.3em)[
    *Docker case study*
  ]

  ITS8020

  #metropolis.divider
  
  #set text(size: .8em, weight: "light")
  Tavo Annus

  Dec 15, 2026
]

#slide[
  = System overview
  Docker is not a single app, but uses many small applications.
  - Docker CLI
  - Docker daemon
  - `containerd`
  - `runc`
  - And many other tools
]

#slide[
  = Docker CLI
  Docker CLI is a light weight client to Docker daemon.
  - Uses REST over `/var/run/docker.sock`
  - Every command is API request + result printing
  - CLI is open source and has many alternatives (Podman, buildx, docker-compose, etc.)
  #note[
    Try `curl --unix-socket /var/run/docker.sock http://localhost/images/json`
  ]
]

#slide[
  = Docker daemon (`dockerd`)
  Long running background process that manages entire life-cycle of containers/networks/images/volumes.

  Daemon doesn't run the containers, but acts as a manager/orchestrator.

  See #link("https://docs.docker.com/reference/cli/dockerd/")[docs] and #link("https://docs.docker.com/reference/api/engine/")[API docs].
]

#slide[
  = Docker images
  Docker Engine uses union filesystem (AUFS, btrfs, vfs)

  ```docker
  FROM ubuntu:26.04           # Layer 0: Base (multiple layers)
  RUN apt-get update          # Layer 1
  RUN apt-get install -y git  # Layer 2
  COPY ./app /opt/app         # Layer 3
  CMD ["sleep", "10"]         # Metadata only
  ```
  See #link("https://specs.opencontainers.org/image-spec/manifest/")[OCI Manifest spec]
]

#slide[
  = Docker images: layers
  Layer is identified by SHA-256 hash of it's content.

  This is useful for:
  - Cache
  - Deduplication
  #figure(image("fig/docker-image-layers-cache.png", height: 50%))
]

#slide[
  = Docker runtime: `containerd` and `runc`
  `containerd` acts as a high-level runtime (#link("https://containerd.io/docs/2.4/")[docs])
  - Manages images & snapshots (overlay2)
  - Tells `runc` to start / stop containers
  `runc` acts as a low-level runtime (#link("https://github.com/opencontainers/runc")[readme])
  - Single binary that does the "heavy lifting"
  - Reads OCI spec and runs container

]

#slide[
  = Docker runtime: `containerd` and `runc`
  #figure(image("fig/docker-container-runtime.png", height: 100%))
]

#slide[
  = Inside `runc`
  #figure(image("fig/docker-runc-sequence.png"))
]

#slide[
  = Container isolation: Linux namespaces
  Linux uses namespaces for scoping.
  Docker typically uses 7 different namespaces:
  1. PID - Process isolation (cannot interfere with host processes)
  2. NET - Network isolation (separate NIC, own loopback, interfaces)
  3. MNT - Own filesystem, but host mounts are visible
  4. UTS - Hostname & domain name
  5. IPC - Isolates `/dev/shm` (shared memory, semaphores, msg queues)
  6. USER - UID & GID
  7. CGROUP - Only sees its own resources
]

#slide[
  = Container isolation: Linux namespaces

  Try `sudo unshare --user --map-root-user /bin/bash` and then run `whoami` & `id`.

  #note[
    There are more namespaces, so you can do more isolation if you wish.
  ]
]

#slide[
  = Resource control: cgroups

  Docker uses cgroups v2.

  ```sh
  # Strat process
  yes > /dev/null
  
  # Configure cgroup
  ls /sys/fs/cgroup
  sudo mkdir /sys/fs/cgroup/demo # Create new cgroup
  sudoedit /sys/fs/cgroup/demo/cgroup.procs # Add PID
  sudoedit /sys/fs/cgroup/demo/cpu.max # Set max CPU
  ```
]

#slide[
  = Storage driver: overlay2
  Images are read-only, but containers also need to write files.

  Solution: Add extra layer on top that is writeable.

  Use "copy on write" for efficiency: Nothing is copied until you write/delete, then file is copied to writable layer and update is made.
  - Optimal for disk size
  - Fast startup
  - Image can still be shared
]

#slide[
  = Storage driver: overlay2
  ```sh
  # Simplified version of what Docker does behind the scenes
mount -t overlay overlay \
  -o lowerdir=/var/lib/docker/overlay2/l/LAYER1:/var/lib/docker/overlay2/l/LAYER2 \
  -o upperdir=/var/lib/docker/overlay2/abc123/diff \
  -o workdir=/var/lib/docker/overlay2/abc123/work \
  /var/lib/docker/overlay2/abc123/merged
  ```
]

#slide[
  = Networking: how to interact with the world
  Docker uses 4 components to set up networking:
  1. `veth` pairs - Virtual cables connecting the container to the host
  2. `docker0` bridge - A virtual network switch that connects all containers
  3. `iptables DNAT` - Rewrites destination addresses for incoming packets
  3. `iptables SNAT` - Rewrites source addresses for outgoing packets 
]

#slide[
  #figure(image("fig/docker-networking-flow.png"))
]

#slide[
  = Networking: how to interact with the world
  ```sh
  ip -c a
  sudo iptables-save
  
  docker run -p 8080:80 nginx

  ip -c a
  sudo iptables-save
  ```
]