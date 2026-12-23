# SIPp

A scripted SIP peer in Docker, with no users and no password. `uas.xml` rings, answers with PCMU
and waits for the BYE; `uac.xml` calls, stays three seconds and hangs up. It uses the
host network, so it needs a Linux host.

## It answers

```bash
docker compose -f ~/dotfiles/vms/sipp/compose.yml up -d --build
```

Call `sip:anything@127.0.0.1:5070`, over UDP. The audio comes back as an echo. With
[sipx](https://github.com/oornnery/sipx):

```bash
env -u SIPX_PASSWORD uvx --python 3.14 sipx call sip:uas@127.0.0.1:5070 --duration 3
```

## It calls

To a client that listens on `127.0.0.1:5062`, here as user `bob`:

```bash
docker compose -f ~/dotfiles/vms/sipp/compose.yml run --rm --build sipp \
  -sf uac.xml 127.0.0.1:5062 -i 127.0.0.1 -mi 127.0.0.1 -ci 127.0.0.1 -p 5071 -mp 6100 -s bob -m 1
```

`-m` is how many calls to make and `-r` how many per second. The exit code is 0 when all
of them passed. For another machine or a VM, use this host's address in place of
`127.0.0.1`, there and in the `command` of `compose.yml`.

## Check, logs, stop

```bash
ss -lnu 'sport = :5070'    # one line below the header: it is up
docker logs sipp           # the counters of each message
docker rm -fv sipp         # stop
```
