# keyword.local

Give random IPs and ports easy names like `mc.local`. Works with any TCP or UDP service (Minecraft, SSH, Postgres, DNS, web apps…) on Linux and Windows. Starts on boot.

## Install

**Linux** (systemd):
```bash
sudo ./install.sh
```

**Windows** (Administrator PowerShell, needs Python 3.9+):
```powershell
.\install.ps1
```

## Use

```bash
keyword-local add mc 203.0.113.10:25780 --listen 25565   # mc.local -> Minecraft server
keyword-local add db 10.0.0.7:5432                          # db.local:5432
keyword-local add dns 10.0.0.1:53 --udp                     # UDP
keyword-local add game 10.0.0.9:27015 --both                # TCP + UDP
keyword-local ls
keyword-local rm db tcp/5432                                # remove one route
keyword-local rm mc                                       # remove a name
```

Use `sudo` on Linux. `--listen` sets the local port (default: same as the target's). Changes apply within ~2 seconds.

## How it works

Each name gets its own loopback address (`127.77.0.x`) in your hosts file, and a small daemon forwards that address's ports to the real `ip:port`. No HTTP `Host` header is involved, so any protocol works.

Names only resolve on the machine running it.
