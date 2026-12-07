# My Homelab

A zero-cost home lab built from a repurposed phone and a Windows laptop — built to learn real IT support skills for an Information Communications Technician Level 3 apprenticeship.

## Equipment

- **Samsung Galaxy A15** — Termux Linux server, SSH, Python, Nmap
- **Windows 11 laptop** — AMD Ryzen AI 7 350, 8 cores / 16 threads, 16GB RAM, main workstation and VMs
- **Ubuntu 26.04.1 LTS in WSL 2** — laptop sandbox, SSH, Nmap, Python web hosting
- **256GB M.2 SSD** — left disconnected for now, to be checked later for OTG / enclosure compatibility
- **Home router** — Wi-Fi network connecting all lab devices

## What I built so far

| # | Project | What it shows |
|---|---------|---------------|
| 1 | Termux Linux Environment | Linux on Android, package mirrors, fixing slow installs |
| 2 | SSH Remote Administration | SSH server on port 8022, remote login from Windows |
| 3 | Python Web Hosting | Website hosted on the phone on port 8080, accessed from laptop |
| 4 | First Nmap Scan | Network scanning, port identification, service discovery |
| 5 | SSH Troubleshooting: IP Changed | Diagnosing timed out / refused connections, DHCP IP change |
| 6 | Ubuntu WSL Sandbox on the Laptop | Ubuntu 26.04.1 LTS in WSL 2, SSH on port 22, Nmap scan, Python web server on port 8080 |

Full write-up for every project — commands, errors, fixes, and proof — is in:

**[IT-Projects-Log.md](IT-Projects-Log.md)**

## Skills I'm practising

- Linux administration (Termux / Ubuntu)
- SSH remote administration
- Networking — IP, DNS, DHCP, ports, Nmap
- Web hosting — Python HTTP server
- Troubleshooting — timed out vs refused, IP changes, host keys
- Documentation — one log per project, so I can wipe the server and rebuild it

## What's next

- Wireshark traffic analysis
- Ubuntu Server VM on the laptop (VirtualBox, 2GB RAM)
- Cisco Packet Tracer — routing, switching, VLANs
- Microsoft 365 / Entra ID — via Admin Practice Lab and a free developer trial
- Active Directory — via simulators, as my phone can't run Windows Server
- Security assessment
- Automation with Python and Bash

## Why this lab

I started this lab with no intention of it being for a job. I'm now tailoring every project to first-line IT support: tickets, password resets, new starters, Microsoft 365, networking, and documentation — the work in the Shirley Technologies, Voktis, and String apprenticeships.

---

*Home server: Samsung Galaxy A15, Termux, 256GB SSD. Current IP changes by DHCP — always check the phone before SSH. SSH is port 8022, Python web is port 8080.*
