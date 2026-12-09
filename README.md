*This project has been created as part of the 42 curriculum by ggoncalv.*

# Inception

## Description

Inception sets up a small web infrastructure with Docker Compose inside a virtual machine. It serves a WordPress website over HTTPS, with each service running in its own container, built from its own Dockerfile.

| Service | Role | Port |
|---|---|---|
| `nginx` | Only entry point, TLSv1.2 and TLSv1.3 | 443, published on the host |
| `wordpress` | WordPress and php-fpm | 9000, internal only |
| `mariadb` | WordPress database | 3306, internal only |

A request follows this path: browser → `nginx` → `wordpress` (php-fpm) → `mariadb`.

## Instructions

The project runs on a Debian virtual machine with Docker, the Docker Compose plugin, Git and Make.

The passwords and the `.env` file are not stored in Git. Create them first by following [DEV_DOC.md](DEV_DOC.md), then run this command from the root of the repository:

```bash
make
```

The website is then available at `https://ggoncalv.42.fr` from inside the virtual machine. The browser shows a warning because the certificate is self-signed.

| Command | Effect |
|---|---|
| `make` | Builds the images and starts the services |
| `make down` | Removes the containers and the network, keeps the data |
| `make ps` | Shows the state of the services |
| `make logs` | Shows the logs |
| `make fclean` | Removes everything, **including the website and the database** |
| `make re` | Runs `fclean`, then builds everything again |

See [USER_DOC.md](USER_DOC.md) for using the website and [DEV_DOC.md](DEV_DOC.md) for working on the project.

## Project description

### Use of Docker and included sources

Docker Compose builds three images, then creates the network, the volumes and the containers. No ready-made service image is used: only the `debian:12` base image is pulled.

```text
Makefile                     Commands to build and manage the project
srcs/docker-compose.yml      Services, network, volumes and secrets
srcs/requirements/<service>/
    Dockerfile               How the image is built
    conf/                    Service configuration
    tools/init.sh            Setup executed when the container starts
```

### Main design choices

- **Debian 12** is the penultimate stable version of Debian, as the subject requires.
- **Main process as PID 1:** each `init.sh` ends with `exec "$@"`, so the service replaces the script and receives stop signals directly.
- **Setup runs once:** the scripts check whether the data already exists, so a restart does not reinstall anything.
- **Startup order:** WordPress waits until the MariaDB health check succeeds.
- **Automatic restart:** `restart: always` restarts a container after a crash or a reboot of the virtual machine.

### Virtual Machines vs Docker

| | Virtual machine | Docker container |
|---|---|---|
| Kernel | Runs its own | Shares the host kernel |
| Isolation | Stronger, at hardware level | Lighter, at process level |
| Size and startup | Full system, slower | Application and its dependencies, faster |

This project uses both: the virtual machine isolates the whole project from the computer, and the containers separate the services from each other.

### Secrets vs Environment Variables

Environment variables are simple to use, but they are visible in `docker inspect` and are inherited by child processes. Docker secrets are mounted as files in `/run/secrets`, only in the services that need them.

Here, `.env` holds non-confidential settings such as the domain name and usernames, and secrets hold the passwords. With Docker Compose, secrets remain plain text files on the host, so they are excluded from Git.

### Docker Network vs Host Network

With the host network, a container shares the network of the host, so every port it opens is exposed there. With a Docker bridge network, containers have their own network and reach each other by service name, such as `mariadb:3306`.

This project uses a bridge network named `inception`. Only `nginx` publishes a port.

### Docker Volumes vs Bind Mounts

A bind mount links a host path directly to a container and depends on that path. A named volume is managed by Docker, and can be listed and removed with the `docker volume` commands.

This project uses two named volumes, `mariadb_data` and `wordpress_data`. Their `local` driver options store the data in `/home/ggoncalv/data`, as the subject requires.

## Resources

- [Docker documentation](https://docs.docker.com/)
- [Dockerfile best practices](https://docs.docker.com/build/building/best-practices/)
- [Docker Compose file reference](https://docs.docker.com/reference/compose-file/)
- [Compose secrets](https://docs.docker.com/compose/how-tos/use-secrets/)
- [NGINX: configuring HTTPS servers](https://nginx.org/en/docs/http/configuring_https_servers.html)
- [MariaDB documentation](https://mariadb.com/docs/)
- [WP-CLI commands](https://developer.wordpress.org/cli/commands/)
- [PHP-FPM configuration](https://www.php.net/manual/en/install.fpm.configuration.php)

### Use of AI

Claude Code was used as an assistant for:

- guidance on creating the virtual machine and installing Docker;
- drafting the Dockerfiles, startup scripts, service configuration, Compose file and Makefile;
- explaining the concepts behind those files and suggesting tests;
- drafting this README, `USER_DOC.md` and `DEV_DOC.md`.

The commands and tests were run by the author in the virtual machine.
