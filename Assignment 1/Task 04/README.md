# Task 4 - Host and port discovery with Nmap

![figure](images/fig01.png)

Full SYN scan (rendered from the captured log)

![figure](images/fig02.png)

Full connect scan (rendered from the captured log)

![figure](images/fig03.png)

UDP scan (rendered from the captured log)

| Scan | Duration | Root needed | Handshake | Filtered ports |
|---|---|---|---|---|
| -sT, 4 hosts, all ports | 28.90 s | No | Completes | Reported filtered |
| -sS, 4 hosts, all ports | 27.68 s | Yes | SYN, SYN/ACK, RST | Reported filtered |
| -sU, 10 ports | 37.12 s | Yes | None | open\|filtered ambiguity |

| Timing (-sS, ports 1-200, 1 host) | Duration | Accuracy |
|---|---|---|
| -T2 | 93.65 s | Same open ports |
| -T3 | 13.16 s | Same open ports |
| -T4 | 13.14 s | Same open ports |

![figure](images/fig04.png)

Timing T2 (rendered from the captured log)

![figure](images/fig05.png)

Timing T3 (rendered from the captured log)

![figure](images/fig06.png)

Timing T4 (rendered from the captured log)

![figure](images/fig07.png)

SYN scan packets (rendered from the captured log)

![figure](images/fig08.png)

Connect scan packets (rendered from the captured log)

![figure](images/fig09.png)

Firewall logs half-open SYNs (rendered from the captured log)

SYN scan is called stealthy because the handshake never completes, so the application never accepts a connection. A firewall or IDS logging SYN packets still records it (3 packets above).

| UDP, 10% loss (6 ports, 3 hosts) | Confirmed open | open\|filtered (3 runs) |
|---|---|---|
| No loss | 3 | 1 |
| 10% loss, --max-retries 0 | 3, 3, 3 | 5, 6, 5 |
| 10% loss, --max-retries 6 | 3, 3, 3 | 1, 3, 4 |

Loss inflates open|filtered; more retries reduce it but do not remove it. Propose --max-retries 6, a longer --host-timeout and a repeat scan. Strategy: -sS -T3 over all TCP ports, targeted UDP (53, 137, 161), slow rate for device subnets. Loss was injected with iptables (netem unavailable).
