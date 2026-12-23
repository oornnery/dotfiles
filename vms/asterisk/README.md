# Asterisk

Asterisk 22 in Docker, for SIP and RTP tests: two users, an echo, a tone with digits, presence.
It uses the host network, so it needs a Linux host.

| What            | Where                                                          |
| --------------- | -------------------------------------------------------------- |
| UDP and TCP     | `127.0.0.1:5060`                                               |
| TLS             | `127.0.0.1:5061`, certificate made at the start                |
| RTP             | UDP 10000 to 10020, about ten calls                            |
| Users           | `1001` and `1002`, PCMU and PCMA                               |
| `sip:600@host`  | echo; `#` hangs up                                             |
| `sip:700@host`  | a one-second tone, then reads four digits (or up to `#`) and sends them back |
| `sip:1001@host` | calls the user registered as `1001` (same for `1002`)          |

Digits sent to `700` before the tone ends are lost.

## Start

The passwords are variables, in `~/vms/asterisk/.env`. First time only:

```bash
mkdir -p ~/vms/asterisk
(umask 077; printf 'LAB_PASSWORD_1001=%s\nLAB_PASSWORD_1002=%s\n' \
  "$(openssl rand -hex 12)" "$(openssl rand -hex 12)" > ~/vms/asterisk/.env)
```

```bash
docker compose --env-file ~/vms/asterisk/.env -f ~/dotfiles/vms/asterisk/compose.yml up -d --build -V
```

Keep the `-V`: the image has `/etc/asterisk` in a volume, and without it a changed
config or address does not take effect.

`LAB_IP` is the address it listens on, `127.0.0.1` by default. To reach it from another
machine or a VM, put `LAB_IP=<address of this host>` before the command. That opens it
to the network: only for the test.

## Check, logs, stop

```bash
docker exec asterisk asterisk -rx 'pjsip show transports'   # three of them: it is up
docker exec asterisk asterisk -rx 'pjsip show contacts'     # who is registered
docker logs -f asterisk
docker rm -fv asterisk                                      # stop, with its volumes
```

## Use

Any SIP client: user `1001`, server `127.0.0.1`, the password from the `.env`. With
[sipx](https://github.com/oornnery/sipx):

```bash
export SIPX_PASSWORD="$(sed -n 's/^LAB_PASSWORD_1001=//p' ~/vms/asterisk/.env)"
uvx --python 3.14 sipx register --aor sip:1001@127.0.0.1
uvx --python 3.14 sipx call sip:600@127.0.0.1 --aor sip:1001@127.0.0.1 --trace
```

TLS needs the certificate, which is valid for `localhost` and `LAB_IP` and changes each
time the container is made:

```bash
docker cp asterisk:/etc/asterisk/tls/lab.crt ~/vms/asterisk/lab.crt
uvx --python 3.14 sipx register --aor sip:1001@localhost --transport tls --tls-ca ~/vms/asterisk/lab.crt
```
