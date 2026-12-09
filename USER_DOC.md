# User documentation

This guide is for anyone who uses or administers the website. Run all commands in the virtual machine, from the root of the repository. For a first installation, follow [DEV_DOC.md](DEV_DOC.md).

## Services

| Service | What it does |
|---|---|
| `nginx` | Receives visits over HTTPS |
| `wordpress` | Runs the website and its administration panel |
| `mariadb` | Stores posts, users and settings |

## Start and stop

```bash
make        # start
make down   # stop; the website and its content are kept
```

> **Warning:** `make fclean` and `make re` permanently delete the website and its content.

The services also start automatically with the virtual machine, unless they were stopped with `make down`.

## Access the website

Open these addresses in a browser inside the virtual machine:

- **Website:** `https://ggoncalv.42.fr`
- **Administration panel:** `https://ggoncalv.42.fr/wp-admin`

The browser shows a security warning because the certificate is self-signed. In Firefox, choose **Advanced**, then **Accept the Risk and Continue**.

## Credentials

There are two WordPress accounts. Their usernames are set in `srcs/.env`, and their passwords are in the `secrets` folder.

| Account | Username setting | Password file |
|---|---|---|
| Administrator | `WP_ADMIN_USER` | `secrets/wp_admin_password.txt` |
| Author | `WP_USER` | `secrets/wp_user_password.txt` |

To display the administrator password:

```bash
cat secrets/wp_admin_password.txt
```

To change a password, log in to the administration panel and open **Users → Profile**. Editing a file in `secrets` does not change the password of a website that is already installed. After a change in the panel, the file still contains the old password.

Never share these files or add them to Git.

## Check that everything works

```bash
make ps
curl -kI https://ggoncalv.42.fr
```

The three services must be `Up`, with `mariadb` also marked `healthy`. The second command must return `200 OK`.

If something is wrong, read the messages from the services:

```bash
make logs
```
