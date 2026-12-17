# My WSL Cybersecurity Workbench — Status Update (Dec 16, 2026)

A full status check of every WSL system on my Windows workstation, verified live on the evening of December 16, 2026. This is the lab I use to learn defensive security hands-on: one machine generates evidence, one detects and responds, one watches everything.

## The headline

Tonight the lab completed a full defensive chain, built step by step over two days:

1. **Port Truth** — what's listening
2. **Firewall Change** — what gets through
3. **HTTP Evidence** — what one request leaves behind
4. **Detection** — spotting attack patterns in logs with a hand-written threshold script
5. **Response** — fail2ban banning a source at the firewall, verified live
6. **SIEM visibility** — the same events landing as real alerts in Wazuh

The SOC was then consolidated from a VMware VM into a dedicated WSL distro, and the VM was cleanly stopped — verified, with host memory recovered.

## Platform

- Windows 11 Pro workstation, 32 GB RAM
- WSL2 configured to never sleep (both idle timeouts disabled), so monitoring stays up
- WSL resource pool: 24 logical processors, ~15 GiB RAM, 16 GB swap
- All lab access is key-only SSH over a private Tailscale network; nothing is exposed to the internet
- Host free RAM at check: 6.87 GB, with every lab distro running

## Systems

### ubuntu-target — the monitored target (Running)
Ubuntu 26.04. The "victim" every lab runs against: Apache web server, key-only SSH, Docker for disposable services, UFW firewall with least-privilege rules, fail2ban with two jails (web 404 burst + SSH), and a Wazuh agent shipping logs to the SOC. Uptime 2:48 at check; every service verified active. This is where detection and response were proven: a 12-request probe burst got the source banned at the firewall while legitimate access stayed up.

### wazuh-soc — the SOC (Running)
Dedicated Ubuntu 26.04 distro built tonight. Wazuh all-in-one 4.14.11 (manager, indexer, dashboard), cluster health green, indexer memory capped so it shares the pool politely. Both agents — the target and the Windows host itself — report here and are Active. Verified alerts include invalid-user SSH attempts, web probe 404s, and file-integrity add/modify/delete events on the Windows host. Grafana dashboards read from this indexer.

### kali-linux — the attacker / toolkit (Running)
Kali Linux for offensive practice: scanning, web testing, and CTF work, kept separate from the defensive systems. Win-KeX GUI available. VMware Kali remains for the one job WSL can't do: USB Wi-Fi adapter passthrough.

### archlinux — the second defender (Running)
Arch Linux lab system (arch-lab): SSH, Apache, UFW baseline, forensics-friendly tooling. Built to the same hardening pattern as the target.

### FedoraLinux-45 — the RHEL-family seat (Running)
Fedora 45, moved back to the SSD this week. Exists so Red Hat-family skills (dnf, SELinux, firewalld) have a home next to the Debian-family systems.

### Ubuntu — the parked macOS build (Running)
The original Ubuntu distro holds a working macOS KVM virtual machine (~65 GB). It's preserved untouched — a reminder that lab management includes knowing what not to delete.

### docker-desktop (Stopped)
Docker Desktop's own distro, stopped. Container work runs on Docker Engine inside ubuntu-target instead.

## Security practices demonstrated

- **Least privilege everywhere:** firewall rules scoped to specific sources and ports; SIEM dashboard reader account that can query alerts and nothing else (verified with a negative test); file-integrity monitoring scoped to one folder, no file contents collected
- **Allowlist your own way in:** fail2ban never bans management addresses — tested with a harmless test address before any real ban
- **Verify, don't assume:** every claim in this update was checked live — service states, jail lists, agent status, alert rules, VM shutdown, host memory before/after
- **Incident handling:** a generated admin password was exposed in a log during installation; it was rotated immediately, dependent services updated, and health re-verified
- **Rollback discipline:** the retired VMware SOC is stopped but intact, agent configs backed up, restore path documented
- **Honest limits:** WSL distros share a kernel and network, so this is a learning SOC, not an isolated production sensor; network discovery (NetAlertX) stays on the VMware side where true isolation exists

## Skills this workbench exercises

Linux administration (Ubuntu, Kali, Arch, Fedora), WSL2 architecture, systemd, UFW/iptables/nftables, fail2ban, Wazuh SIEM (agents, rules, file-integrity monitoring), Grafana, Docker, Tailscale, SSH hardening, log analysis with grep/awk, packet capture, firewall change management, and incident response basics.

## What's next

- Approve the SOC distro's Tailscale join for a stable private address
- Decide NetAlertX and alert-history retention on the retired VM
- Lab 6 candidates: hardening (security headers, log levels), or feeding fail2ban bans into Wazuh as correlated alerts
- Keep building toward CompTIA Security+ (SY0-801) with the lab as the practice range

*Built and documented by Typrest Grier — hands-on cybersecurity lab, December 2026.*
