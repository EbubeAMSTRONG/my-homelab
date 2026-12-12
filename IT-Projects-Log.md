# Amstrong's IT Projects Log

Home server: repurposed Samsung Galaxy A15 phone, Termux, 256GB SSD.
Server IP at the time: 192.168.1.205 on 6 Dec 2026 — changed to 10.20.1.31 on 7 Dec 2026 (see Project 5). Always check the current IP before SSH.
Rule: keep this file on laptop / Drive / GitHub, NOT only on the phone server, so wiping the phone doesn't lose the proof.

---

## Project 1 — Termux Linux Environment

Date: 6 Dec 2026
Goal: Turn the old Galaxy A15 into a Linux server with Termux.

What I built:
- Termux Linux environment on the Samsung Galaxy A15
- Working package setup so installs were fast enough to use

Commands I used:
- `termux-change-repo` — changed mirrors

What went wrong, and how I fixed it:
- Error: Termux was kind of slow when installing / updating packages
- Fix: Changed mirrors to everything in `termux-change-repo`

Result / proof:
- Termux working and usable as a Linux environment on the phone

What I'd do differently next time:
- Set the mirrors first, before installing other packages

Cleanup / wipe:
- Not wiped yet — this is the base for Projects 2-4

---

## Project 2 — SSH Remote Administration

Date: 6 Dec 2026
Goal: Log into the phone server remotely from my Windows laptop.

What I built:
- SSH server running in Termux on the Galaxy A15
- Remote login from Windows PowerShell

Commands I used:
- `sshd`
- From laptop: `ssh u0_a579@192.168.1.205 -p 8022`

What went wrong, and how I fixed it:
- No major problems — Amstrong already knew SSH

Result / proof:
- SSH working on port 8022/tcp
- Logged in from Windows laptop as u0_a579@192.168.1.205
- Confirmed later by Nmap: 8022/tcp open

What I'd do differently next time:
- Note: SSH is port 8022, Python web hosting is port 8080 — don't mix them up

Cleanup / wipe:
- Not wiped yet — needed for Projects 3-4

---

## Project 3 — Python Web Hosting

Date: 6 Dec 2026
Goal: Host a website from the phone server and access it from the Windows laptop.

What I built:
- Python HTTP web server running on the Galaxy A15
- Website hosted on the phone, accessed from the Windows laptop
- Milestone 3 completed: working client-server system

Commands I used:
- Python HTTP server on port 8080

What went wrong, and how I fixed it:
- Error: Python web hosting did not work at first because the phone slept and SSH went out
- Fix: Had to redo everything — keep Termux running, use `termux-wake-lock`, keep the phone charging and on Wi-Fi, don't swipe Termux away

Result / proof:
- Website hosted on Samsung Galaxy A15 and accessed from Windows laptop
- Milestone 3 completed

What I'd do differently next time:
- Run `termux-wake-lock` first, before starting the server, so Android doesn't sleep / kill Termux

Cleanup / wipe:
- Not wiped yet — needed for Project 4

---

## Project 4 — First Nmap Scan

Date: 6 Dec 2026, 00:20
Goal: Verify with Nmap that the SSH and web services on the phone were actually open.

What I built:
- First network security investigation with Nmap
- Scanned only my own Samsung: 192.168.1.205

Commands I used:
- `nmap -sT -p 8022,8080 192.168.1.205`
- `-sT` = TCP connect scan, `-p` = ports to check

What went wrong, and how I fixed it:
- No major problems — scan completed in 0.57 seconds

Result / proof:
```
$ nmap -sT -p 8022,8080 192.168.1.205
Starting Nmap 7.993 ( https://nmap.org ) at 2026-12-06 00:20 +0000
Nmap scan report for 192.168.1.205
Host is up (0.00062s latency).

PORT     STATE SERVICE
8022/tcp open  oa-system
8080/tcp open  http-proxy

Nmap done: 1 IP address (1 host up) scanned in 0.57 seconds
```
- 8022/tcp open = SSH remote administration (Nmap guesses the service name as `oa-system`, but we know it's SSH)
- 8080/tcp open = Python HTTP web server (Nmap guesses `http-proxy`)
- Milestone 4 completed — 4 of 7 milestones done

What I learned:
- A server can run multiple services at the same time, each on a different port
- TCP connectivity, port identification, network scanning, service discovery

What I'd do differently next time:
- Run the `-sV` version scan next: `nmap -sV -p 8022,8080 127.0.0.1`, and `curl -I http://127.0.0.1:8080`

Cleanup / wipe:
- Not wiped yet

---

## Project 5 — SSH Troubleshooting: IP Changed (7 Dec 2026)

Date: 7 Dec 2026
Goal: Log into the phone server again from Windows, after it stopped responding at the old IP.

What happened:
- Tried the old address from 6 Dec, and it failed 3 times:
```
PS C:\Users\amstr> ssh u0_a579@192.168.1.205 -p 8022
ssh: connect to host 192.168.1.205 port 8022: Connection aborted
PS C:\Users\amstr> ssh u0_a579@192.168.1.205 -p 8022
ssh: connect to host 192.168.1.205 port 8022: Connection timed out
PS C:\Users\amstr> ssh u0_a579@192.168.1.205 -p 8080
ssh: connect to host 192.168.1.205 port 8080: Connection timed out
```

What went wrong, and how I fixed it:
- Error 1 — `Connection aborted` / `Connection timed out` on 192.168.1.205, port 8022
  - Cause: the phone's IP had changed. It was no longer 192.168.1.205. The laptop was trying to reach a device that wasn't there any more — the router had given the phone a new address by DHCP, or the phone was on a different Wi-Fi network.
  - Fix: found the phone's current IP on the phone (Settings → Wi-Fi → connected network). New IP was 10.20.1.31.
- Error 2 — Tried SSH on port 8080
  - Cause: 8080 is the Python web server port, not SSH. SSH on Termux is 8022.
  - Fix: use `-p 8022` for SSH, `-p 8080` is only for the website.
- Error 3 — `Connection refused` on the new IP, port 8080
  - `ssh u0_a579@10.20.1.31 -p 8080` → `Connection refused`
  - Cause: nothing was listening on 8080 at that moment — the Python web server wasn't running. Refused is different from timed out: timed out = no route / host not reachable, refused = host is reachable, but no service on that port.
  - Fix: use the right port, 8022, for SSH.
- Host key warning on first login to the new IP — this is normal, not an error:
```
The authenticity of host '[10.20.1.31]:8022' can't be established.
ED25519 key fingerprint is SHA256:+JMK7L80QoToX3j6YOlGFZOwdTOZDAIEgnewMp6Jj/M.
This host key is known by the following other names/addresses:
    C:\Users\amstr/.ssh/known_hosts:7: [192.168.1.205]:8022
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added '[10.20.1.31]:8022' (ED25519) to the list of known hosts.
```
  - Cause: SSH had seen this same phone before, but at the old IP 192.168.1.205. The new IP 10.20.1.31 was unknown, so it asked to confirm.
  - Fix: typed `yes`, checked the fingerprint matched the phone, and it was added to known_hosts.

Result / proof — login succeeded:
```
PS C:\Users\amstr> ssh u0_a579@10.20.1.31 -p 8022
u0_a579@10.20.1.31's password:
Welcome to Termux!
~ $
```

What I learned:
- Always check the phone's current IP before SSH — DHCP can change it, especially after a restart or a different Wi-Fi network. 192.168.1.205 was the old IP, 10.20.1.31 is the new one.
- SSH = port 8022, Python web = port 8080. Don't mix them up.
- `Connection timed out` = host not reachable at that IP. `Connection refused` = host is reachable, but no service on that port.
- A host-key warning on a new IP is expected when the same device moves IP — verify the fingerprint, then accept it.

What I'd do differently next time:
- Set a static IP / DHCP reservation on the router for the phone, so the IP doesn't keep changing
- Or, before SSH, run `ip a` in Termux on the phone to confirm the current IP
- Keep a note of the current IP at the top of this log — updated 7 Dec 2026: 10.20.1.31

Cleanup / wipe:
- Not wiped — this was a fix, not a rebuild

---

## Project 6 — Ubuntu WSL Sandbox on the Laptop

Date: 7 Dec 2026
Goal: Build a safe Ubuntu sandbox on the Windows laptop to practise Linux, SSH, networking and web hosting without breaking Windows — using WSL, which was already on the laptop.

What I built:
- Ubuntu 26.04.1 LTS (Resolute) in WSL 2 on the Windows laptop
- WSL 2.7.10.0, kernel 6.18.33.2, systemd used, username `amstr`, hostname DESKTOP-K1FJ0H5
- Laptop confirmed: AMD Ryzen AI 7 350 w/ Radeon 860M, 8 cores / 16 threads, 16GB RAM (11,535 MB visible to WSL)
- Updated Ubuntu and installed the homelab toolkit: OpenSSH server, Nmap, curl, git, Python 3.14.3

Commands I used:
- In PowerShell: `wsl --list --verbose` — showed only `docker-desktop`, no Ubuntu yet
- In PowerShell: `wsl --install -d Ubuntu`
- In Ubuntu: `sudo apt update && sudo apt upgrade -y` — 183 packages upgraded, 214 MB downloaded
- In Ubuntu: `sudo apt install openssh-server nmap curl git python3 -y`
- In Ubuntu: `ip a`, `nmap -sT localhost`, `python3 -m http.server 8080`
- Backup (snapshot) in PowerShell: `wsl --shutdown`, then `wsl --export Ubuntu C:\Users\amstr\ubuntu-backup.tar`
- Make Ubuntu the default in PowerShell: `wsl --set-default Ubuntu`

What went wrong, and how I fixed it:
- Error: typing `wsl` on its own opened docker-desktop, not Ubuntu — prompt was `DESKTOP-K1FJ0H5:/mnt/host/c/Users/amstr#`, and `ubuntu` / `wsl --list` said "not found" inside it
  - Cause: WSL was already installed, but only Docker Desktop's own hidden Linux distro was in it. There was no Ubuntu distro installed yet.
  - Fix: installed Ubuntu with `wsl --install -d Ubuntu`, created user `amstr`, then set it as default with `wsl --set-default Ubuntu` so `wsl` opens Ubuntu next time.

Result / proof:
```
$ lsb_release -a
Distributor ID: Ubuntu
Description:    Ubuntu 26.04.1 LTS
Release:        26.04
Codename:       resolute
```
```
$ ip a
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500
    inet 172.31.186.108/20 brd 172.31.191.255 scope global eth0
```
```
$ nmap -sT localhost
Starting Nmap 7.98 ( https://nmap.org ) at 2026-12-07 14:16 +0000
Nmap scan report for localhost (127.0.0.1)
Host is up (0.00028s latency).
Not shown: 999 closed tcp ports (conn-refused)
PORT   STATE SERVICE
22/tcp open  ssh

Nmap done: 1 IP address (1 host up) scanned in 0.12 seconds
```
```
$ python3 -m http.server 8080
Serving HTTP on 0.0.0.0 port 8080 (http://0.0.0.0:8080/) ...
```
- 22/tcp open = OpenSSH server is running in WSL
- 172.31.186.108 is WSL's internal NAT IP — different from the phone's Wi-Fi IP (10.20.1.31), because WSL is behind NAT on Windows, not directly on home Wi-Fi
- Python web server on port 8080 works, accessible from Windows at http://localhost:8080
- Size: WSL Ubuntu is about 1-2GB to start, much lighter than a 20GB VirtualBox VM

What I learned:
- WSL is a sandbox too — break Ubuntu in WSL, Windows is untouched
- WSL export / import is the backup, like a VirtualBox snapshot: export to a `.tar` file when clean, unregister and import it back to restore
- WSL networking is NAT, so it gets a 172.31.x.x IP, not a home Wi-Fi IP — a VirtualBox VM with Bridged Adapter would get a real home-network IP instead

What I'd do differently next time:
- Check `wsl --list --verbose` first, before assuming Ubuntu is already installed — docker-desktop is not a usable Ubuntu distro

Cleanup / wipe:
- Not wiped — this is now the laptop sandbox for future projects. Backup file: `C:\Users\amstr\ubuntu-backup.tar` (export after a clean install, restore with `wsl --import`)

## Project 7 — PowerShell PC Health Check

Date: 12 Dec 2026
Goal: Write a read-only PowerShell script that reports the health of a Windows PC in one run — the first diagnostic a support tech runs when a user says their PC is slow or the internet is not working.

What I built:
- `Check-PCHealth.ps1` — reports computer name and model, Windows version and build, last boot and uptime, free disk space with a low-space warning, RAM total and free, network interfaces with IP address, gateway and DNS servers, an internet ping test and a DNS resolution test
- The report is shown on screen and saved to `PC-Health-Report.txt`
- The script only reads information. It changes nothing on the PC.

Commands I used:
- `.\Check-PCHealth.ps1`
- `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` — needed once, for that PowerShell window only
- `Get-CimInstance Win32_PhysicalMemory` — to check the physical RAM
- Inside the script: `Get-CimInstance Win32_OperatingSystem`, `Get-CimInstance Win32_LogicalDisk`, `Get-NetIPConfiguration`, `Test-Connection`, `Resolve-DnsName`

What went wrong, and how I fixed it:
- Error 1 — `File ... cannot be loaded. The file ... is not digitally signed. You cannot run this script on the current system.`
  - Cause: Windows blocks unsigned PowerShell scripts by default. That is a safety feature, not a bug in the script.
  - Fix: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`, then run the script again. `-Scope Process` means it only applies to that one PowerShell window; closing the window restores the protection.
- Error 2 — The first report listed five network interfaces, most of them useless: VPN adapters and Bluetooth with 169.254.x.x addresses and placeholder DNS servers.
  - Cause: 169.254.x.x is a self-assigned address Windows gives an adapter that could not get an address from DHCP — in practice, an adapter that is not really connected. The script was listing every interface that had any IPv4 address.
  - Fix: changed the filter from interfaces with an IPv4 address to interfaces with a default gateway: `Where-Object { $_.IPv4DefaultGateway }`. Only the real Wi-Fi connection has a gateway, so the second report listed Wi-Fi only.
- Surprise — RAM reported 23.2 GB visible to Windows, but the laptop was recorded as 16 GB.
  - Check: `Get-CimInstance Win32_PhysicalMemory` showed 4 channels of 6 GB.
  - Result: the laptop has 24 GB RAM. The earlier 16 GB figure was wrong, and the spec in this log and the README has been corrected.

Result / proof:

![Project 7 PC health report, with local IP address, gateway, DNS, laptop name and username redacted](Project7-report-redacted.png)

```
PC Health Report
================
Generated: 2026-12-12 19:23:57

Computer
--------
Name: [redacted]
Manufacturer/model: LENOVO 83JR
Operating system: Microsoft Windows 11 Home (build 26300)
Last boot: 12/12/2026 18:11:49
Uptime: 0 days, 1 hours, 12 minutes

Disk C:
-------
Size: 951.6 GB
Free: 552.8 GB (58.1%)
Disk space OK (warning threshold: 15% free).

Memory
------
RAM total visible to Windows: 23.2 GB
RAM free now: 8.6 GB

Network
-------
Interface: Wi-Fi
  IPv4 address: [redacted - private home network address]
  Default gateway: [redacted]
  DNS servers: [redacted]
Internet ping test (8.8.8.8): OK
DNS test (microsoft.com): OK

End of report.
```
- Disk space confirmed: 552.8 GB free, so there is room for the Active Directory virtual machine later.
- Windows 11 Home confirmed, which means no Hyper-V — the Active Directory lab will use VirtualBox.
- Internet and DNS both tested OK from one script run.

What I learned:
- Execution policy is a safety gate for scripts, and `-Scope Process` is the safe way through it for a script you have read and trust.
- A 169.254.x.x address means the adapter did not get a DHCP address — a useful clue when diagnosing "no internet" tickets.
- Filtering output matters: a report a support tech can read in ten seconds is worth more than a complete dump of every adapter.
- Check the hardware, do not trust the spec you wrote down earlier — the laptop had 24 GB RAM, not 16 GB.

What I'd do differently next time:
- Filter the network interfaces from the start, and add a warning for high uptime, since "have you restarted it?" is a real first-line question.

Cleanup / wipe:
- Nothing to clean up. The script is read-only and the report is a text file.

---

## Project 8 — Backup and Tested Restore

Date: 12 Dec 2026
Goal: Prove the Ubuntu WSL backup from Project 6 can actually be restored — by restoring it as a separate test distro, without touching the real Ubuntu.

What I built:
- A tested restore process: verify the backup file, restore it as `Ubuntu-Test`, prove the restored copy works, time everything, then remove only the test copy
- A fresh, verified backup to replace the old one: `ubuntu-backup-2026-12-12.tar`, 1.63 GB

Commands I used:
- `wsl --list --verbose`
- `Get-Item` on the backup file to check its size and date
- `Measure-Command { wsl --import Ubuntu-Test ... }` — timed restore
- `wsl -d Ubuntu -- bash -lc 'whoami && lsb_release -d && which ssh nmap python3 git'` — prove the real Ubuntu works
- `wsl --shutdown`, then `Measure-Command { wsl --export Ubuntu ... }` — fresh backup, timed
- `tar -tf <backup file>` — read through the whole archive to verify it, exit code 0 means every file is readable
- `wsl -d Ubuntu-Test -- bash -lc '... && echo RESTORE-TEST-OK'` — prove the restored copy works
- `wsl --unregister Ubuntu-Test` — remove only the test copy

What went wrong, and how I fixed it:
- Error — The first test restore failed after 11.1 seconds: `Truncated tar archive detected while reading data` / `bsdtar: Error exit delayed from previous errors.`
  - Cause: the original backup from 7 Dec 2026 was only 0.21 GB and incomplete. The export had never finished, so the file looked like a backup but could never restore. `Ubuntu-Test` was not created, and the real Ubuntu was untouched.
  - Fix: proved the real Ubuntu still worked (right user, Ubuntu 26.04.1 LTS, ssh/nmap/python3/git present), shut WSL down cleanly, and exported a fresh backup to a new filename. The fresh export took 46.6 seconds and produced a 1.63 GB file — nearly 8 times bigger than the truncated one, which confirmed the first export never completed.
  - Then verified the fresh archive with `tar -tf` before restoring. It passed, and the timed restore of the fresh backup completed in 24.7 seconds.

Result / proof:

![Project 8 restore test, with username redacted](Project8-restore-test-redacted.png)

- Old backup: 0.21 GB, restore FAILED in 11.1 seconds, truncated archive.
- Fresh backup: 1.63 GB, archive check passed, restore completed in 24.7 seconds.
- Restored copy proved working: correct user, Ubuntu 26.04.1 LTS, ssh/nmap/python3/git all present, `RESTORE-TEST-OK`.
- Cleanup: `Ubuntu-Test` unregistered successfully, list back to Ubuntu and docker-desktop only, real Ubuntu then started and returned `REAL-UBUNTU-OK`.

What I learned:
- A backup you have never restored is just a hope. The file existing, with a sensible name and date, proved nothing — only the restore test exposed that it was incomplete.
- File size is a clue: 0.21 GB for a whole Ubuntu install with a toolkit should have looked suspicious next to the real 1.63 GB.
- Verify the archive before you need it: `tar -tf` reads the whole file and would have caught the truncation on day one.
- Test restores are safe when you restore to a separate name. The real system is never at risk, and cleanup is one command aimed at the test copy only — read that command twice before pressing Enter.

What I'd do differently next time:
- Run the archive check and a test restore immediately after every backup, not five days later.
- Keep the backup filename dated, so a fresh backup never silently overwrites the last known-good one.

Cleanup / wipe:
- `Ubuntu-Test` removed. The truncated old backup file was left in place as evidence; the fresh verified backup is the one to keep.

---

## Homelab plan — zero-cost, from the plan Amstrong shared 6 Dec 2026

Equipment:
- Samsung Galaxy A15 — Termux, SSH, Python, Nmap
- Windows 11 laptop — Lenovo 83JR, AMD Ryzen AI 7 350 w/ Radeon 860M, 8 cores / 16 threads, 24GB RAM, main workstation and VMs — RAM corrected 12 Dec 2026, Project 7 above
- Ubuntu 26.04.1 LTS in WSL 2 — laptop sandbox, DONE 7 Dec 2026, Project 6 above
- 256GB M.2 SSD — left disconnected for now, to be checked later for OTG / enclosure compatibility with the phone. Don't buy an enclosure or hub yet.
- Home router — Wi-Fi network connecting all lab devices

Note: laptop processor confirmed 7 Dec 2026 — AMD Ryzen AI 7 350. Free disk space confirmed 12 Dec 2026 — 552.8 GB free of 951.6 GB.

Laptop RAM budget (24GB):
- Windows 11 and background apps: 8-10GB
- One VM at a time: 4GB, two small VMs possible if Windows stays responsive
- Don't run Ubuntu and Kali VMs at the same time at first
- Use Packet Tracer without a VM, Wireshark directly on Windows

Installation order:
1. Termux — Samsung — DONE
2. OpenSSH, Python, Git, Nmap — Samsung — DONE
   - Fix from the plan: Termux had no mirror selected, and `dnutils` was a typo — correct package is `dnsutils`
   - `termux-change-repo`, then `pkg update && pkg upgrade -y`
   - `pkg install openssh python git nmap curl dnsutils -y`
   - Verify: `ssh -V`, `python --version`, `git --version`, `nmap --version`
3. WSL Ubuntu — Windows — DONE 7 Dec 2026, Project 6 above
4. VirtualBox — Windows — next
5. Ubuntu Server — Windows VM, 2GB RAM initially — next
6. Wireshark — Windows
7. Cisco Packet Tracer — Windows, via NetAcad
8. Kali Linux — Windows VM, later, 2-4GB

Roadmap (7 projects):
1. Linux server — SSH, users, permissions — DONE, Projects 1-2 above
2. Network investigation — IP, DNS, ports, Nmap — DONE, Project 4 above
3. Web server — HTTP, Python, hosting — DONE, Project 3 above
4. Network simulation — Routing, switching, VLANs — Packet Tracer — NOT DONE
5. Security assessment — Scanning, vulnerabilities, remediation — NOT DONE
6. Automation — Python and Bash — NOT DONE
7. Infrastructure lab — Virtualisation, backups, networking — NOT DONE

Suggested GitHub repo: `my-homelab`
```
my-homelab/
├── networking/
├── linux/
├── cybersecurity/
├── python/
├── server-projects/
├── diagrams/
└── documentation/
```
For every project record: goal, equipment/software, commands/config, problems, fix, screenshots/results.

---

## Template — copy this for the next project

Project:
Date started / finished:
Goal:

What I built:
-
-

Commands I used:
-
-

What went wrong, and how I fixed it:
- Error:
- Fix:

Result / proof:
- Screenshot:
- It works because:

What I'd do differently next time:

Cleanup / wipe:
-
