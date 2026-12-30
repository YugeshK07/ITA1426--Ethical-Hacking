# Task 8 - Network topology and attack surface

![figure](images/fig01.png)

traceroute/mtr raw output (rendered from the captured log)

![figure](images/fig02.png)

traceroute/mtr topology

![figure](images/fig03.png)

nmap -O --traceroute raw output (rendered from the captured log)

![figure](images/fig04.png)

nmap -O --traceroute topology

![figure](images/fig05.png)

passive capture raw output (rendered from the captured log)

![figure](images/fig06.png)

passive capture topology

| Against 5 machines, 6 addresses | traceroute/mtr | Nmap | Passive |
|---|---|---|---|
| Found | Paths to targets supplied | 6/6 addresses | 2 (router, winfs) |
| Errors | Cannot discover hosts | Router shown twice; OS guess inexact | 3 machines missing, DMZ invisible |
| Stealth | Low-medium | Lowest | Highest |
| Needs ICMP | Yes (replies) | Not on this LAN | No |
| Keeping updated | Rerun per host | One command | Leave capture running |

![figure](images/fig07.png)

ICMP blocked (rendered from the captured log)

![figure](images/fig08.png)

TCP fallback (rendered from the captured log)

With ICMP blocked, UDP traceroute and mtr failed; TCP traceroute still reached the portal but lost hop 1; Nmap still found the 6 addresses; passive capture was unchanged. Fallback: nmap -Pn with a port list, TCP traceroute and ARP. The router address seen passively came from the tester's own ARP request.

| Rank | Attack surface | Reason |
|---|---|---|
| 1 | Portal 80/443 | Public, injection and data access |
| 2 | DNS 53 | Zone transfer leaks network |
| 3 | SSH 22 | Remote login, weak password |
| 4 | FTP 21, SMB 139/445 | Anonymous or guest data |
| 5 | nginx 8080, SNMP 161 | Outdated and information leak |

Choice: Nmap, checked against passive capture. Exposure ranking assumes the portal is internet-facing.
