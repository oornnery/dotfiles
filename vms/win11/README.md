# Windows 11 test VM

Windows 11 in Docker (`dockurr/windows`, KVM). Ports are open on 127.0.0.1 only: keep
them there, because SSH takes the key but also the image's default password. The key and the disk (about 20 GB, grows to 48 GB) stay in
`~/vms/win11/`, never here: `storage/` is the VM, deleting it deletes Windows.

First time, make the folder and the key. The first start then installs Windows and runs
`oem/install.bat`, which turns SSH on with that key:

```bash
mkdir -p ~/vms/win11/storage
ssh-keygen -t ed25519 -N '' -C win11-lab -f ~/vms/win11/key
```

Then:

```bash
docker compose -f ~/dotfiles/vms/win11/compose.yml up -d    # start (about a minute to boot)
~/dotfiles/vms/win11/win 'whoami'                           # run PowerShell in it
docker compose -f ~/dotfiles/vms/win11/compose.yml stop     # shut down
```

Screen: <http://127.0.0.1:8006>. The user is `Docker`, an administrator.

## A project in the VM

`~/projects` is shared, read-only, as `\\host.lan\Data`: the VM can read every project
there, their `.env` files too. Copy one in before building:

```powershell
robocopy \\host.lan\Data\myapp C:\myapp /MIR /XD .git .venv node_modules
```

Nothing but Windows is installed. A tool put in later (`uv`, MinGit) may not be on the
PATH of an SSH session: start the command with `$env:Path = "<its folder>;$env:Path"`.

## A window needs the desktop session

An SSH command runs in session 0, with no desktop: a window opens but never gets the
keyboard, and a tray icon has no tray. To run in the logged-in desktop, write the
commands in a `job.ps1`, starting with the `Set-Location` they need. `it.ps1` runs it as
a scheduled task in that session, waits and prints its log:

```bash
scp -i ~/vms/win11/key -P 2222 ~/dotfiles/vms/win11/it.ps1 job.ps1 Docker@127.0.0.1:C:/Users/Docker/
~/dotfiles/vms/win11/win 'powershell -ExecutionPolicy Bypass -File C:\Users\Docker\it.ps1 -Timeout 900'
```
