# ITA14 Ethical Hacking - Assignment 1 (CO1)

SentryCare Multi-Specialty Hospital Vulnerability Assessment Report

| Student Name | K YUGESH |
|---|---|
| Register Number | 1965260172 |
| GitHub URL | https://github.com/YugeshK07/ITA1426--Ethical-Hacking/tree/main/Assignment%201 |
| Date of testing | 30-12-2026 |

# Lab, scope and honest limitations

The lab is built from Linux network namespaces on one Ubuntu 24.04 host (2 CPU cores). Each node has its own IP stack but shares the kernel and filesystem, so these are not full VMs. All data is dummy data.

![figure](images/fig01.png)

Lab topology (ground truth)

| Item from the brief | What was actually used |
|---|---|
| Windows Server VM | Not available. Samba file server stand-in; no Windows or RDP testing |
| Kali VM | kali namespace on Ubuntu with the tools installed |
| Nessus Essentials | NOT RUN (needs activation code). Stand-in: Nmap NSE vuln scripts |
| OpenVAS/GVM | NOT RUN (vulnerability feed unreachable). Stand-in: Nikto |
| Maltego CE | NOT RUN (account and GUI needed). Stand-in: Graphviz entity graph |
| Google dorking | Lab is not indexed; dork filters applied to a local mirror |
| Burp Suite | Manual review with curl and a headless browser |
| Wireshark | tshark (Wireshark command line) |
| 4-core machine | 2 cores available |

# Rules of Engagement

 Rules of Engagement (self-authorization) - SentryCare lab
Tester: K YUGESH (Reg. No. 1965260172)     Point of contact: K YUGESH
Issued: 30-12-2026 22:03 IST      Time window: 7 days from issue
Scope: 10.10.10.0/24 and 10.10.20.0/24, self-built isolated namespaces only. Task 10 extension: 10.10.30.0/24 (cloud stand-in, IoT stand-ins).
Permitted: discovery, port/service/version scanning, vulnerability identification, passive capture, non-destructive web testing.
Prohibited: DoS, data exfiltration, exploitation beyond proof of presence, any production or third-party system.
Data: dummy records only. Stop immediately if anything outside scope is reached.
Legal basis: IT Act 2000 s.43 makes access/scanning without the owner's permission actionable and s.66 makes it an offence when done dishonestly or fraudulently; ss.66B-66F cover related offences (stolen resources, identity theft, cheating by personation, privacy violation, cyber terrorism). Every activity here is on systems the tester owns, under this written permission. CERT-In Directions (28 April 2022) require real incidents to be reported within 6 hours.
Student signature: ____________________


# Seeded ground truth (13)

| ID | Host | Seeded weakness |
|---|---|---|
| G1 | linux | Anonymous FTP |
| G2 | linux | SSH root and password login |
| G3 | linux | Outdated nginx 1.14.0 |
| G4 | dnsfs | DNS zone transfer open |
| G5 | winfs | SMB guest share |
| G6 | winfs | SMB signing not required |
| G7 | portal | SQL injection login |
| G8 | portal | IDOR on medical reports |
| G9 | portal | Database backup exposed |
| G10 | portal | Booking accepts past date / negative fee |
| G11 | linux | SNMP community public |
| G12 | portal | Reflected XSS |
| G13 | linux | Weak password nurse/nurse123 |
