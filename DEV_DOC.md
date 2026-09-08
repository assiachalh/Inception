# Developer Documentation

This document describes how to set up, build, and operate the Inception stack from a developer's point of view.

## Table of Contents
- [Prerequisites](#prerequisites)
- [Environment Setup](#environment-setup)
- [Configuration Files](#configuration-files)
- [Secrets](#secrets)
- [Building and Launching](#building-and-launching)
- [Repository / Compose Structure](#repository--compose-structure)
- [Useful Commands](#useful-commands)
- [Data Storage and Persistence](#data-storage-and-persistence)
- [Rebuilding a Single Service](#rebuilding-a-single-service)

## Prerequisites

- Linux (native or VM). Docker Desktop on macOS/Windows also works for local dev, but the project targets a native Linux + Docker Engine setup (as required for evaluation).
- `docker` (Engine) and Docker Compose (`docker compose` plugin or `docker-compose` standalone).
- `make`.
- `sudo`/root access, to write `/etc/hosts` and to create the host directories used by the bind-mounted volumes.
- A free `login.42.fr`-style hostname resolving to `127.0.0.1`.

Check versions:
```bash
docker --version
docker compose version
make --version
```

## Environment Setup

1. Clone the repo:
   ```bash
   git clone <repository_url> Inception && cd Inception
   ```
2. Create `srcs/.env` (git-ignored) with the non-sensitive configuration consumed by `docker-compose.yml`:
   ```dotenv
   DOMAIN_NAME=login.42.fr

   MYSQL_DATABASE=wordpress
   MYSQL_USER=wp_user
   MYSQL_ROOT_PASSWORD_FILE=/run/secrets/db_password   # if root pw is also a secret

   WP_ADMIN_USER=admin
   WP_ADMIN_EMAIL=admin@example.com
   WP_TITLE=Inception

   WP_USER=editor
   WP_USER_EMAIL=editor@example.com
   ```
   Adjust variable names to whatever your `docker-compose.yml` and entrypoint scripts actually expect — this is a template, not a fixed schema.
3. Create the two secret files (see [Secrets](#secrets) below).
4. Point the domain to localhost:
   ```bash
   echo "127.0.0.1 login.42.fr" | sudo tee -a /etc/hosts
   ```
5. Make sure the host paths used for bind-mounted volumes exist and are writable (the `Makefile`/`docker-compose.yml` may create these automatically — check `srcs/docker-compose.yml` for the exact host paths under each service's `volumes:` section).

## Configuration Files

| File | Purpose |
|---|---|
| `srcs/.env` | Non-sensitive environment variables consumed by `docker-compose.yml` and passed into containers. **Never committed.** |
| `srcs/docker-compose.yml` | Defines every service (mandatory + bonus), their build context, networks, volumes, and dependencies. |
| `srcs/requirements/<service>/Dockerfile` | Build instructions for each service's image (base image, installed packages, copied config, entrypoint). |
| `srcs/requirements/<service>/conf/*` | Static configuration copied into the image at build time (e.g. `nginx.conf`, `maria.conf`, `word.conf`, `static.conf`, `adminer.conf`). |
| `srcs/requirements/<service>/tools/*` | Entrypoint/setup shell scripts run when the container starts — they read secrets/env vars and finish configuring the service before starting its main process. |

## Secrets

Two secret files live in `secrets/` at the repository root:

- `secrets/db_password.txt` — MariaDB application user password.
- `secrets/wp_password.txt` — WordPress admin password.

They are declared in `docker-compose.yml` under the top-level `secrets:` key and mounted read-only inside the relevant containers at `/run/secrets/<secret_name>`. The `tools/` entrypoint scripts read the password from that path (e.g. `$(cat /run/secrets/db_password)`) rather than from an environment variable — this keeps the actual value out of `docker inspect`, image layers, and process environment dumps.

Both files must exist and be non-empty before `make` is run, and must never be committed to Git (add `secrets/*.txt` and `srcs/.env` to `.gitignore`).

## Building and Launching

The `Makefile` at the repo root wraps Docker Compose:

```bash
make          # equivalent to: docker compose -f srcs/docker-compose.yml up --build -d
              # (plus creating any host directories the volumes need)
make down     # docker compose -f srcs/docker-compose.yml down
make clean    # down + remove built images/dangling resources for this project
make fclean   # clean + remove the host directories backing the volumes (destroys data)
make re       # fclean && make
```

Read `Makefile` for the exact targets/paths used in this repo — the above is the intended behavior.

To build/run without `make`, directly with Compose:
```bash
cd srcs
docker compose up --build -d
```

## Repository / Compose Structure

```
.
├── Makefile
├── secrets/
│   ├── db_password.txt
│   └── wp_password.txt
└── srcs/
    ├── docker-compose.yml
    └── requirements/
        ├── mariadb/        Dockerfile + conf/maria.conf + tools/script.sh
        ├── nginx/          Dockerfile + conf/nginx.conf
        ├── wordpress/      Dockerfile + conf/word.conf + tools/script.sh
        └── bonus/
            ├── adminer/      Dockerfile + conf/adminer.conf + tools/script.sh
            ├── ftp_server/   Dockerfile + tools/ftp.sh
            ├── portainer/    Dockerfile + tools/start.sh
            ├── redis/        Dockerfile + tools/redis.sh
            └── static_page/  Dockerfile + conf/static.conf + tools/index.html
```

Each service is built from its own `Dockerfile` (no pre-built application images pulled from Docker Hub, per subject constraints), joined together on a single **user-defined bridge network** declared in `docker-compose.yml`, so containers can resolve each other by service name (`mariadb`, `wordpress`, `nginx`, `redis`, etc.).

## Useful Commands

**Containers**
```bash
docker ps                          # list running containers + status
docker ps -a                       # include stopped ones
docker logs -f <container_name>    # follow logs of one container
docker exec -it <container_name> sh   # shell into a running container
docker restart <container_name>    # restart a single service
```

**Compose (run from srcs/)**
```bash
docker compose ps                  # status of the whole stack
docker compose logs -f <service>   # logs for one service defined in compose
docker compose up --build -d <service>   # rebuild/restart just one service
docker compose down                # stop and remove all containers/network
```

**Images**
```bash
docker images                      # list built images
docker image prune                 # remove dangling/unused images
```

**Volumes**
```bash
docker volume ls                   # list volumes
docker volume inspect <volume>     # see mountpoint / host path / driver
```

**Networks**
```bash
docker network ls
docker network inspect <network_name>   # see connected containers, subnet, DNS
```

## Data Storage and Persistence

Two pieces of state must persist across restarts and rebuilds:

1. **MariaDB data** (`/var/lib/mysql` inside the `mariadb` container) — all WordPress content, tables, and users.
2. **WordPress files** (`/var/www/html` inside the `wordpress` container) — WordPress core, themes, plugins, and uploaded media.

Both are declared as **named Docker volumes** in `docker-compose.yml`, bound to fixed paths on the host (as required by the subject) rather than plain bind mounts to arbitrary developer directories. This means:

- `make down` / `make clean` → containers are removed, **data is kept** (the volumes still exist on the host).
- `make fclean` → the host directories backing the volumes are deleted, so the **data is wiped** — the next `make` starts from a fresh WordPress install.
- Data is fully decoupled from the container lifecycle: rebuilding an image (`make re`) does not touch the persisted database or files unless `fclean` was run first.

To inspect where a volume actually lives on disk:
```bash
docker volume inspect <volume_name>
```
and look at the `Mountpoint` field.

## Rebuilding a Single Service

When iterating on one service (e.g. after editing `nginx.conf` or a `tools/script.sh`):
```bash
cd srcs
docker compose up --build -d nginx
```
This rebuilds only the `nginx` image and recreates only that container, leaving the rest of the stack (and all volumes) untouched.