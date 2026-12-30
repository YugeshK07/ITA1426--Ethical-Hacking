# Task 2 - Passive, semi-passive and active reconnaissance

![figure](images/fig01.png)

Passive: nothing public for a .lab name (rendered from the captured log)

![figure](images/fig02.png)

Semi-passive page load and certificate (rendered from the captured log)

![figure](images/fig03.png)

Active footprinting (rendered from the captured log)

![figure](images/fig04.png)

What a firewall would see (rendered from the captured log)

| Information | Passive | Semi-passive | Active |
|---|---|---|---|
| IP ranges | No | No | Yes (2 /24 subnets) |
| Subdomains | No | No | Yes, 6 names (AXFR) |
| Names / emails | No | Yes, 3 | Email only (DNS) |
| Software versions | No | Yes, Apache 2.4.58 | Yes |
| Open ports | No | Only 80/443 used | Yes |

| Technique | Timeline (IST) | Logged by firewall/IDS? | Accuracy / speed | Legal risk if scope wrong | Phase |
|---|---|---|---|---|---|
| Passive | 22:03:05 | No | Empty for lab; instant | Lowest | Reconnaissance |
| Semi-passive | 22:03:05 | Ordinary web log line | Accurate, narrow; <1 s | Low to moderate | Reconnaissance / footprinting |
| Active | 22:03:05 to 22:04:21 | Yes (packet counters) | Richest; about 75 s | Highest | Footprinting, scanning |

Shodan, Censys, certificate-transparency and breach databases cannot contain private addresses or a .lab domain (crt.sh was also unreachable), so no results are claimed for them. Phases: reconnaissance gathers information; footprinting builds the target profile; scanning probes hosts and ports; enumeration extracts service detail such as shares and versions (Task 5).

On a live hospital, active probing can trip monitoring or disturb medical devices, and unauthorised access falls under IT Act s.43/66. Decision: active footprinting on the replica only; passive/semi-passive first on any real engagement, with written permission.
