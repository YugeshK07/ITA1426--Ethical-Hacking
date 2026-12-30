# Task 10 - Re-apply and adapt the methodology

Added 10.10.30.0/24: a local AWS emulator (moto) and 10 infusion-pump emulators (single-threaded, small backlog). A 1-second heartbeat measured disruption. Cloud and pumps are stand-ins.

| Old assumption | Now invalid because | Change |
|---|---|---|
| Scope = two subnets | New cloud account and devices | New RoE; follow provider pentest policy (AWS allows listed services only) |
| Network tools are enough | Cloud risks are in configuration | Add posture check |
| Fast scanning is acceptable | Pumps drop beats | Slow, serial, read-only |
| One weekly report | Different owners and urgency | Separate cadence per stream |

![figure](images/fig01.png)

Pump disruption measurements (rendered from the captured log)

![figure](images/fig02.png)

Cloud posture findings (rendered from the captured log)

![figure](images/fig03.png)

Strategy A scan (rendered from the captured log)

Unchanged pipeline: discovery and port scan still run; vulnerability stages saw none of the cloud misconfigurations; 2 of 10 pumps were reported filtered although running; 24.1% of heartbeats were missed, so it is unsafe. (It used Nmap -sS -sV -T4 plus Nuclei technology/exposure templates.)

| Criterion | A Retain + extend | B Modify tools and cadence | C Redesign, three streams |
|---|---|---|---|
| Coverage | Ports only, 0 cloud issues | 10/10 pumps, 5 cloud issues | Same tools as B, deeper per stream |
| Legal correctness | Weak (old RoE) | Good if RoE updated | Best |
| Disruption | 24.1% beats missed | 0 of 790 missed | Expected as B |
| Time | 135 s scan | 44 s scan plus cloud check | Highest effort; tight in 1 week |
| How applied | Run | Run | Design only; its IoT and cloud scans are those of B |

Decision: MODIFY (B), borrowing separate RoE documents from C. It keeps the Task 9 scoring and fixes disruption and cloud blindness. B checks only ports and status pages, so it is less deep than A. It would still fail for a pump using an undocumented proprietary protocol.

AI-assisted triage (evaluated by discussion; this report was itself prepared with an AI assistant): it speeds summarising, but can invent CVEs, over-trust banners and repeat scanner false positives, and its reasoning is hard to show an auditor. Use it to draft and group only; a human verifies every finding and severity against raw evidence, especially for medical devices.
