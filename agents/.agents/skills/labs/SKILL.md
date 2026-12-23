---
name: labs
description: My test labs in ~/dotfiles/vms - a Windows 11 VM and servers to test against, in Docker. Use when something must be checked on Windows or against a real server (SIP, RTP), instead of reporting that it cannot be tested here.
---

`~/dotfiles/vms/README.md` lists the labs. Each has a `README.md`: what it needs, start,
use, check, stop. Read the one you need before running it.

1. Running already? `docker ps`. Another session may be using it: share it, do not
   restart or stop it.
2. Something it needs is missing (key, folder, variable) → its README says how to make it.
3. Start it, wait until its check passes, run the test, read the lab's log on a failure.
4. Stop only what you started, the way its README says. Never delete `~/vms/<lab>/`: the
   disk, keys and passwords are there.

No lab fits → say which one is missing. A new one is a folder in `~/dotfiles/vms/` with
`compose.yml` and `README.md`, and a row in the list, when the user asks for it.

The repo is public: keys, passwords, disks, captures and real addresses stay in
`~/vms/<lab>/`, out of the repo.
