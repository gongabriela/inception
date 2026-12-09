# Developer documentation

This guide explains how to install, build and maintain the project. Run all commands in the virtual machine, from the root of the repository.

## Set up the environment

### Prerequisites

- A Debian virtual machine with a user named `ggoncalv` who can use `sudo`
- Docker Engine with the Docker Compose plugin
- Git, Make and OpenSSL
- The user in the `docker` group

For another login, replace `ggoncalv` in `Makefile`, `srcs/docker-compose.yml`, `srcs/requirements/nginx/conf/inception.conf` and `srcs/.env`.

### Domain name

Point the domain to the local machine:

```bash
echo "127.0.0.1 ggoncalv.42.fr" | sudo tee -a /etc/hosts
```

### Configuration file

Create `srcs/.env`:

```env
DOMAIN_NAME=ggoncalv.42.fr
MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
WP_TITLE=Inception
WP_ADMIN_USER=ggoncalv
WP_ADMIN_EMAIL=ggoncalv@example.com
WP_USER=visitante
WP_USER_EMAIL=visitante@example.com
```

The administrator username must not contain `admin`.

### Secrets

Generate the four passwords:

```bash
mkdir -p secrets
for name in db_password db_root_password wp_admin_password wp_user_password; do
    openssl rand -hex 16 > "secrets/$name.txt"
done
```

Do this only before the first installation. The passwords are applied when the database and the website are created, so replacing the files later breaks the match with the existing data.

`secrets/` and `srcs/.env` are listed in `.gitignore` and must never be committed.

## Build and launch

```bash
make
```

This creates the data folders, then runs `docker compose -f srcs/docker-compose.yml up -d --build`. On the first start, the WordPress container downloads and installs the website, so NGINX may answer `502` for a few seconds.

## Manage containers and volumes

| Command | Effect |
|---|---|
| `make ps` | Shows the state of the services |
| `make logs` | Shows the logs of all services |
| `make down` | Removes the containers and the network, keeps the data |
| `make fclean` | Removes containers, images, volumes **and all data** |
| `make re` | Runs `fclean`, then `make` |
| `docker logs -f wordpress` | Follows the logs of one service |
| `docker exec -it wordpress sh` | Opens a shell in a container |
| `docker volume ls` | Lists the volumes |
| `docker volume inspect srcs_mariadb_data` | Shows where a volume stores its data |

To open the database as the WordPress user:

```bash
docker exec -it mariadb mariadb -u wpuser -p"$(cat secrets/db_password.txt)" wordpress
```

To check the main process of a container:

```bash
docker exec nginx cat /proc/1/comm
```

After changing a Dockerfile, a configuration file or a script, run `make` again to rebuild the image and recreate its container.

## Data storage and persistence

| Volume | Path in the container | Path on the virtual machine |
|---|---|---|
| `srcs_mariadb_data` | `/var/lib/mysql` | `/home/ggoncalv/data/mariadb` |
| `srcs_wordpress_data` | `/var/www/html` | `/home/ggoncalv/data/wordpress` |

The data is stored outside the containers, so it survives `make down`, a crash, a rebuild and a reboot.

On startup, each script checks whether its setup is already done:

- `mariadb` looks for `/var/lib/mysql/.ready`;
- `wordpress` looks for `wp-config.php`, then checks the installation and the second user.

Removing a volume with Docker does not delete the files in `/home/ggoncalv/data`. This is why `make fclean` deletes those folders separately, with `sudo` because the files belong to the service users.
