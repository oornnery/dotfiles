# RTPengine

RTPengine 12 in Docker (Alpine's package), for media relay tests. It runs in user space:
no kernel module, no privileges. It uses the host network, so it needs a Linux host.

| What         | Where                                                             |
| ------------ | ----------------------------------------------------------------- |
| Control (ng) | UDP `127.0.0.1:2223`: bencode messages, `ping`, `offer`, `answer` |
| Media        | `127.0.0.1`, UDP 30000 to 30100                                   |

It speaks no SIP. Something has to send it the SDP of each call through the ng protocol:
a proxy (Kamailio and OpenSIPS have a module for it) or the code under test. The Asterisk
and FreeSWITCH labs do not use it.

## Start

```bash
docker compose -f ~/dotfiles/vms/rtpengine/compose.yml up -d --build
```

`LAB_IP` is the media address, `127.0.0.1` by default. To reach it from another machine or
a VM, put `LAB_IP=<address of this host>` before the command. That opens it to the
network: only for the test. The control port has no password and stays on `127.0.0.1`.

## Use

A message is a cookie, a space and a bencoded dictionary; the reply repeats the cookie.
An `offer` takes `call-id`, `from-tag` and `sdp`, and returns the SDP with the relay's
address and port, to send on to the other side; the `answer` adds `to-tag` and does the
same on the way back; `delete` ends the call. The
[ng protocol](https://rtpengine.readthedocs.io/en/latest/ng_control_protocol.html) has
the rest.

## Check, logs, stop

```bash
bash -c 'exec 3<>/dev/udp/127.0.0.1/2223; printf "1 d7:command4:pinge" >&3; timeout 2 head -c 18 <&3'   # 1 d6:result4:ponge
docker logs -f rtpengine
docker rm -f rtpengine                                                                                   # stop
```
