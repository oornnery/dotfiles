# FreeSWITCH

FreeSWITCH 1.10 in Docker (Alpine's package, no SignalWire token), for SIP and RTP tests:
two users, an echo, a tone with digits. The same numbers as the
[Asterisk lab](../asterisk/) on other ports, so both can run together. It uses the host
network, so it needs a Linux host.

| What            | Where                                                                       |
| --------------- | --------------------------------------------------------------------------- |
| UDP and TCP     | `127.0.0.1:5080`; no TLS                                                    |
| RTP             | UDP 20000 to 20040                                                          |
| Users           | `1001` and `1002`, PCMU and PCMA                                            |
| `sip:600@host`  | echo                                                                        |
| `sip:700@host`  | a one-second tone, then reads four digits (or up to `#`) and sends them back |
| `sip:1001@host` | calls the user registered as `1001` (same for `1002`)                       |
| Event socket    | `127.0.0.1:8021`, for `fs_cli`                                              |

Every call needs a user and password, the echo too. On `700` the client must keep
sending audio, silence included, or the digits are not read.

## Start

The passwords are variables, in `~/vms/freeswitch/.env`. First time only:

```bash
mkdir -p ~/vms/freeswitch
(umask 077; printf 'LAB_PASSWORD_1001=%s\nLAB_PASSWORD_1002=%s\nLAB_PASSWORD_ESL=%s\n' \
  "$(openssl rand -hex 12)" "$(openssl rand -hex 12)" "$(openssl rand -hex 12)" > ~/vms/freeswitch/.env)
```

```bash
docker compose --env-file ~/vms/freeswitch/.env -f ~/dotfiles/vms/freeswitch/compose.yml up -d --build
```

`LAB_IP` is the address SIP and RTP listen on, `127.0.0.1` by default. To reach it from
another machine or a VM, put `LAB_IP=<address of this host>` before the command. That
opens it to the network: only for the test. The event socket stays on `127.0.0.1`.

## Check, logs, stop

```bash
docker exec freeswitch sh -c 'fs_cli -p "$LAB_PASSWORD_ESL" -x "sofia status"'   # lab RUNNING: it is up
docker exec freeswitch sh -c 'fs_cli -p "$LAB_PASSWORD_ESL" -x "sofia status profile lab reg"'
docker exec freeswitch sh -c 'fs_cli -p "$LAB_PASSWORD_ESL" -x "sofia global siptrace on"'   # SIP in the log
docker exec freeswitch tail -f /var/log/freeswitch/freeswitch.log
docker rm -f freeswitch                                                           # stop
```

`docker logs` stays empty: the log is that file.

## Use

Any SIP client: user `1001`, server `127.0.0.1:5080`, the password from the `.env`. With
[sipx](https://github.com/oornnery/sipx):

```bash
export SIPX_PASSWORD="$(docker exec freeswitch printenv LAB_PASSWORD_1001)"
uvx --python 3.14 sipx register --aor sip:1001@127.0.0.1:5080
uvx --python 3.14 sipx call sip:600@127.0.0.1:5080 --aor sip:1001@127.0.0.1:5080 --trace
```

The whole configuration is `freeswitch.xml`; after a change, start it again with the same
command.
