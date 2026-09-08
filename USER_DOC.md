# User Documentation

This document explains how to use the Inception stack as an end user or administrator — no technical/Docker knowledge required beyond following the steps below.

## Table of Contents
- [What This Stack Provides](#what-this-stack-provides)
- [Starting and Stopping the Project](#starting-and-stopping-the-project)
- [Accessing the Website](#accessing-the-website)
- [Accessing the Administration Panel](#accessing-the-administration-panel)
- [Credentials](#credentials)
- [Checking That Everything Is Running](#checking-that-everything-is-running)
- [Bonus Services Access](#bonus-services-access)
- [Troubleshooting](#troubleshooting)

## What This Stack Provides

This project runs a complete WordPress website, made of several small services working together:

| Service | What it does |
|---|---|
| **NGINX** | The "front door" of the site. It's the only thing reachable from outside, and it handles secure (HTTPS) connections. |
| **WordPress** | The actual website / blog engine — this is what visitors see. |
| **MariaDB** | The database where all WordPress content (posts, pages, users, settings) is stored. |
| **Adminer** *(bonus)* | A simple web page to look at and edit the database directly. |
| **Redis** *(bonus)* | Speeds up the website by caching data in memory. |
| **FTP server** *(bonus)* | Lets you upload/download WordPress files (themes, plugins, media) over FTP. |
| **Portainer** *(bonus)* | A dashboard to see and control all the running containers. |
| **Static page** *(bonus)* | A small extra website, separate from WordPress. |

All of these run inside isolated **Docker containers** on the same machine — you don't need to install WordPress, MariaDB, or NGINX yourself.

## Starting and Stopping the Project

Everything is controlled from the root of the repository using `make`.

**Start everything:**
```bash
make
```
This builds all the necessary images (the first time only, or after changes) and starts every service in the background. It can take a few minutes the first time.

**Stop everything (keeps your data):**
```bash
make down
```

**Stop and remove containers/images (keeps your data):**
```bash
make clean
```

**Full reset, including deleting all website/database data:**
```bash
make fclean
```
⚠️ Use this only if you really want to erase everything and start from a blank site.

**Rebuild everything from scratch:**
```bash
make re
```

## Accessing the Website

Once the stack is running, open a browser and go to:

```
https://login.42.fr
```

(replace `login` with the actual domain configured in the project's `.env` file).

Your browser will most likely show a **"connection is not private"** warning. This is expected — the site uses a self-signed TLS certificate (not one issued by a public authority), which is normal for a local/school project. You can safely proceed past the warning.

## Accessing the Administration Panel

The WordPress admin panel (called **wp-admin**) is where you manage the site: write posts, install themes, change settings, etc.

Go to:
```
https://login.42.fr/wp-admin
```

Log in with the WordPress administrator account that was configured when the project was set up (see [Credentials](#credentials) below).

If the bonus services are enabled, you also have:
- **Adminer** (database admin): `https://login.42.fr:8080` (or the configured port) — log in with the MariaDB credentials.
- **Portainer** (Docker admin): `https://login.42.fr:9443` (or the configured port) — create an admin account on first visit.

*(Exact ports depend on the project's `docker-compose.yml`/`.env` configuration — check with whoever set up the environment if unsure.)*

## Credentials

No password is hardcoded anywhere in the code or committed to the Git repository. Credentials live in two places:

1. **`srcs/.env`** — non-sensitive configuration: the domain name, database name, database username, WordPress admin username/email. This file is not tracked by Git.
2. **`secrets/` folder** (at the repository root) — the actual passwords, kept as plain text files, never printed to logs and never stored inside a Docker image:
   - `secrets/db_password.txt` — MariaDB user password.
   - `secrets/wp_password.txt` — WordPress administrator password.

To find or change a credential:
- Open the corresponding file in `secrets/` to read the current password.
- To change a password, edit the file, then restart the affected service (`make re` for a full, guaranteed-clean restart).

**Never commit the contents of `secrets/` or `.env` to version control.**

## Checking That Everything Is Running

List all running containers and their status:
```bash
docker ps
```
Every Inception container should show a status of `Up` (and healthy, if a healthcheck is configured). A container in a restart loop (status flips between `Up` and `Restarting`) indicates a problem.

Check the logs of a specific service, e.g. WordPress:
```bash
docker logs wordpress
```
(replace `wordpress` with `nginx`, `mariadb`, `redis`, etc. as needed).

Quick end-to-end check: if `https://login.42.fr` loads the WordPress homepage in a browser, the whole chain (NGINX → PHP-FPM/WordPress → MariaDB) is working correctly.

## Bonus Services Access

| Service | How to check it |
|---|---|
| Adminer | Open its URL in a browser, log in with the DB credentials, confirm you can see the `wordpress` database and its tables. |
| Redis | `docker exec -it redis redis-cli ping` should return `PONG`. |
| FTP server | Connect with any FTP client to the configured host/port using the FTP credentials; you should see the WordPress files. |
| Portainer | Open its URL, log in, confirm all Inception containers appear in the dashboard. |
| Static page | Open the configured URL/path in a browser; it should load independently of WordPress. |

## Troubleshooting

- **Browser shows a certificate warning** → expected, self-signed certificate; proceed anyway.
- **Site doesn't load at all** → make sure `login.42.fr` is mapped to `127.0.0.1` in your hosts file, and that `make` finished without errors (`docker ps` shows all containers `Up`).
- **"Error establishing a database connection"** → MariaDB likely isn't ready yet or crashed; check `docker logs mariadb`.
- **Forgot the admin password** → read it from `secrets/wp_password.txt` (or `db_password.txt` for the database).