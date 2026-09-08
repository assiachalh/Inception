*This project has been created as part of the 42 curriculum by aschalh.*

# Inception

## Table of Contents
- [Description](#description)
- [Instructions](#instructions)
- [Project Architecture](#project-architecture)
- [Design Choices & Comparisons](#design-choices--comparisons)
  - [Virtual Machines vs Docker](#virtual-machines-vs-docker)
  - [Secrets vs Environment Variables](#secrets-vs-environment-variables)
  - [Docker Network vs Host Network](#docker-network-vs-host-network)
  - [Docker Volumes vs Bind Mounts](#docker-volumes-vs-bind-mounts)
- [Bonus Features](#bonus-features)
- [Resources](#resources)

## Description

**Inception** is a system administration project from the 42 School curriculum. Its goal is to set up a small, production-style infrastructure entirely inside **Docker containers**, each service built from a **custom Dockerfile** (no ready-made images from Docker Hub except the base OS image), orchestrated together with **Docker Compose**.

The mandatory infrastructure is made of three containers, each running its own dedicated service, all on a single virtual machine:

- **NGINX** — the single entry point of the infrastructure. It terminates TLS (TLSv1.2/TLSv1.3 only) and is the only container exposing a port (443) to the host.
- **WordPress + PHP-FPM** — the website itself, served as a FastCGI application (no built-in web server) processed by NGINX.
- **MariaDB** — the database used by WordPress to store its data.

Each service runs in its own container, restarts automatically on crash, and containers communicate exclusively through a dedicated **Docker network**. Persistent data (the database and the WordPress files) is stored on the host via **Docker volumes**, so it survives container restarts and rebuilds. No credentials are hardcoded or committed to the repository: passwords are injected through a `.env` file and **Docker secrets**.

The pedagogical goal of this project is to understand, from the ground up, how containers actually work (namespaces, cgroups, overlay filesystems), how to write minimal and secure Dockerfiles, how Docker Compose orchestrates multi-container applications, and how to reason about networking, persistence, and secret management the way it is done in real infrastructure.

## Instructions

### Requirements
- A Linux machine (native or VM) with `docker` and `docker-compose`/`docker compose` installed.
- `make`.
- Root or `sudo` privileges (to add a host entry and to create the data directories used by the volumes).
- A domain name of the form `login.42.fr` pointing to `127.0.0.1` (added to `/etc/hosts`), where `login` matches the value of `DOMAIN_NAME` in the `.env` file.

### Setup
1. Clone the repository:
   ```bash
   git clone <repository_url> Inception
   cd Inception
   ```
2. Fill in a `.env` file inside `srcs/` (not committed to git) with at least:
   ```
   DOMAIN_NAME=login.42.fr
   MYSQL_DATABASE=wordpress
   MYSQL_USER=wp_user
   WP_ADMIN_USER=...
   WP_ADMIN_EMAIL=...
   WP_USER=...
   WP_USER_EMAIL=...
   ```
3. Fill in the actual secret values (never committed) in:
   - `secrets/db_password.txt`
   - `secrets/wp_password.txt`
4. Add the domain to your hosts file:
   ```bash
   echo "127.0.0.1 login.42.fr" | sudo tee -a /etc/hosts
   ```

### Build & Run
The whole infrastructure is driven through the `Makefile` at the root:

```bash
make          # builds all images and starts every container (mandatory + bonus)
make down     # stops and removes the containers
make clean    # stops containers and removes images/networks
make fclean   # clean + removes all persisted volume data on the host
make re       # fclean + make (full rebuild from scratch)
```

Under the hood, `make` calls `docker compose -f srcs/docker-compose.yml up --build -d` and creates the host directories used by the bind-mounted volumes before starting the stack.

### Access
Once the stack is up, the WordPress site is reachable at:
```
https://login.42.fr
```
(the certificate is self-signed, so the browser will show a security warning — this is expected).

## Project Architecture

```
.
├── Makefile                         # build/start/stop/clean entry point
├── secrets/                         # sensitive values, never committed
│   ├── db_password.txt
│   └── wp_password.txt
└── srcs/
    ├── docker-compose.yml           # orchestrates all mandatory + bonus services
    └── requirements/
        ├── mariadb/                 # database service
        ├── nginx/                   # reverse proxy / TLS termination
        ├── wordpress/               # WordPress + PHP-FPM
        └── bonus/
            ├── adminer/              # web UI to inspect/manage MariaDB
            ├── ftp_server/           # FTP access to the WordPress volume
            ├── portainer/            # web UI to manage the Docker environment
            ├── redis/                # object cache for WordPress
            └── static_page/          # extra static website served by NGINX
```

Each service directory follows the same pattern: a `Dockerfile` that builds a minimal, purpose-built image on top of a lightweight base distribution, a `conf/` folder for configuration files copied into the image, and a `tools/` folder holding the entrypoint/setup script that configures and launches the service at container startup.

## Design Choices & Comparisons

### Virtual Machines vs Docker
A **virtual machine** virtualizes hardware: a hypervisor runs a full guest OS (its own kernel, drivers, init system) on top of the host, which makes VMs heavy (gigabytes of disk, slow boot, high memory overhead) but gives very strong isolation, since the guest kernel is fully separate from the host's.

A **Docker container** virtualizes the operating system instead of the hardware: every container shares the host's kernel and is isolated from other processes using kernel features — **namespaces** (PID, network, mount, UTS, IPC, user) for isolation of what a process can see, and **cgroups** to limit and account for the resources (CPU, memory, I/O) it can use. Because there is no second kernel to boot, containers start in milliseconds, are measured in megabytes, and pack far more densely on the same hardware.

This project runs several containers *inside a single VM* (the 42 evaluation VM), which combines both models: the VM gives a fully isolated environment for the whole exercise, and Docker gives lightweight, reproducible isolation between the individual services (NGINX, WordPress, MariaDB) that make up the application — mirroring how real infrastructure is deployed.

### Secrets vs Environment Variables
**Environment variables** (declared in the `.env` file and injected via `env_file`/`environment` in `docker-compose.yml`) are convenient for *non-sensitive* configuration (domain name, database name, usernames): they are simple, visible with `docker inspect`, and readable by any process in the container and, on some setups, by anything with access to the container's process table.

**Docker secrets** are used here for the two passwords (`db_password.txt`, `wp_password.txt`). Instead of being exposed as environment variables, a secret is mounted as a **read-only file** inside the container (under `/run/secrets/<name>`), and it is never visible in `docker inspect`, in the image layers, or in `docker-compose.yml` itself — only the path to the secret file is referenced there. The entrypoint scripts read the password from that file at container startup instead of from an environment variable. This is the correct pattern for anything sensitive: passwords, API keys, private keys should never travel as plain environment variables or be baked into an image.

### Docker Network vs Host Network
With the **host network** driver, a container shares the host's network stack directly: no isolation, no virtual interface, and the container's ports *are* the host's ports.

This project instead defines a dedicated **user-defined bridge network** in `docker-compose.yml`. Every container gets its own virtual network interface, its own IP on that private subnet, and Docker's embedded DNS lets containers reach each other **by service name** (e.g. WordPress connects to `mariadb:3306`, NGINX proxies to `wordpress:9000`) instead of hardcoded IPs. Only NGINX exposes a port to the host (443); MariaDB and PHP-FPM are reachable *only* from other containers on that network, never directly from the host or the outside world. This gives isolation between the infrastructure and the host, and isolation between services and anything outside the defined network — closer to how a real backend network is segmented from the public internet.

### Docker Volumes vs Bind Mounts
A **bind mount** maps an arbitrary path on the host filesystem directly into a container. It's simple and useful for development (e.g. live-reloading source code), but it depends entirely on the host's directory layout, its permissions are managed by the host OS, and Docker does not manage its lifecycle.

A **Docker volume** is storage that Docker itself creates and manages (by default under `/var/lib/docker/volumes/`), decoupled from any specific host path. Volumes are the recommended way to persist data produced by containers because Docker handles their lifecycle, they work identically across platforms, and they can be backed up, migrated, or driven by storage plugins independently of the container.

This project uses named volumes, bound to fixed host paths (as required by the subject) for the two pieces of state that must survive a container restart or rebuild: the MariaDB data directory and the WordPress files. This keeps the database and the site's content on the host, so `make down && make up` never loses data, while `make fclean` explicitly wipes that persisted data when a totally clean slate is needed.

## Bonus Features

- **Adminer** — lightweight web UI to browse and manage the MariaDB database.
- **FTP server** — exposes the WordPress volume over FTP for direct file access/transfer.
- **Portainer** — web UI to visualize and manage the Docker environment (containers, images, volumes, networks) of this project.
- **Redis** — in-memory object cache used by WordPress to speed up page rendering.
- **Static page** — an additional, independent static website served by NGINX alongside WordPress, written in plain HTML.

## Resources

### Classic references
- [Docker official documentation](https://docs.docker.com/)
- [Docker Compose file reference](https://docs.docker.com/compose/compose-file/)
- [Docker Secrets documentation](https://docs.docker.com/engine/swarm/secrets/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [WordPress + PHP-FPM with NGINX (official WordPress handbook)](https://wordpress.org/documentation/)
- [MariaDB documentation](https://mariadb.com/kb/en/documentation/)
- [Linux namespaces — man7.org](https://man7.org/linux/man-pages/man7/namespaces.7.html)
- [cgroups — man7.org](https://man7.org/linux/man-pages/man7/cgroups.7.html)

### AI usage
AI (Claude) was used during this project as a **learning mentor**, not as a code generator for the deliverable itself:
- Building a personal, from-scratch curriculum to understand Docker fundamentals (namespaces, cgroups, OverlayFS, Docker Compose networking/volumes model) before writing any Dockerfile.
- Explaining the reasoning behind the mandatory subject rules (why PID 1 matters, why each service needs its own Dockerfile, why secrets differ from environment variables) so the implementation choices could be justified during evaluation rather than copied.
- Reviewing/debugging already-written Dockerfiles, entrypoint scripts, and `nginx.conf` for correctness and to prepare for the peer-evaluation defense.
- Drafting and structuring this `README.md` from the actual project layout and subject requirements.
All actual Dockerfiles, configuration files, and entrypoint scripts were written and tested by the author(s).