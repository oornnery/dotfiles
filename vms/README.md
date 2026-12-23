# Test labs

Machines and servers for tests, in Docker. One folder each, with its `compose.yml`.
Not linked into `$HOME`: run them from here. Each folder's README says what the lab needs
and how to start, use, check and stop it; agents get here through the `labs` skill.

| Folder                      | What it is                                              |
| --------------------------- | ------------------------------------------------------- |
| [`asterisk`](asterisk/)     | Asterisk 22: SIP over UDP, TCP and TLS, echo and digits |
| [`freeswitch`](freeswitch/) | FreeSWITCH 1.10: SIP over UDP and TCP, echo and digits  |
| [`rtpengine`](rtpengine/)   | RTPengine 12: a media relay, driven by the ng protocol  |
| [`sipp`](sipp/)             | SIPp: a scripted SIP peer that answers or calls         |
| [`win11`](win11/)           | Windows 11 with SSH, on KVM                             |

All of them are containers. The SIP and RTP ones use the host network
(`network_mode: host`), so they answer on this machine's own address, as if installed
on it: SIP and SDP carry addresses inside the message, which Docker's port mapping breaks.

This repo is public. Only definitions live here; disks, keys, `.env` files, logs and
captures stay in `~/vms/<lab>/`. A password is a variable in `compose.yml`
(`${LAB_PASSWORD:?}`), never a value, and addresses are local or from the
documentation ranges (`192.0.2.0/24`). Ports open on `127.0.0.1` only, unless the lab
needs the host network.
