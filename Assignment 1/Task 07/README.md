# Task 7 - Web application scanning

Targets: custom hospital portal and DVWA (security level low).

![figure](images/fig01.png)

Nikto on portal (rendered from the captured log)

![figure](images/fig02.png)

Nikto on DVWA (rendered from the captured log)

![figure](images/fig03.png)

ZAP exported report

![figure](images/fig04.png)

Portal home (browser screenshot)

![figure](images/fig05.png)

Backup listing (browser screenshot)

![figure](images/fig06.png)

SQL injection input (browser screenshot)

![figure](images/fig07.png)

Login bypassed (browser screenshot)

![figure](images/fig08.png)

Patient 2 reading patient 3 report (browser screenshot)

![figure](images/fig09.png)

Past date accepted (browser screenshot)

![figure](images/fig10.png)

DVWA default credentials (browser screenshot)

![figure](images/fig11.png)

Manual review notes (rendered from the captured log)

| OWASP 2021 | Nikto | ZAP | Manual |
|---|---|---|---|
| A01 Access control | Directory listing | Directory browsing; DVWA path traversal, redirect | IDOR, listing |
| A02 Crypto failures | - | - | No HTTPS redirect, self-signed cert |
| A03 Injection | - | SQLi, XSS | SQLi, XSS |
| A04 Insecure design | - | - | Past date, negative fee |
| A05 Misconfiguration | Headers, listings | Headers, CSP | Backup file |
| A06 Outdated components | Server banner only | Version leak only | - |
| A07 Auth failures | Cookie flag | Cookie flags | DVWA admin/password |
| A08, A09, A10 | - | - | Not tested |

|  | Nikto | ZAP | Manual |
|---|---|---|---|
| False positives | DEBUG verb seen | Not all alerts verified | None among those shown |
| Business logic | No | No | Yes |
| Technical misconfiguration | Yes | Yes | Partly |

A tester who knows the workflow would also check double booking, booking for another patient, fee tampering and report access by role. Sprint workflow for one person: 1) Nikto, 2) ZAP, 3) 30-60 minutes manual on login, reports and booking.
