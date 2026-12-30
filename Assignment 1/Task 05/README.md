# Task 5 - Service enumeration and banner grabbing

![figure](images/fig01.png)

Manual banners (rendered from the captured log)

![figure](images/fig02.png)

-sV linux (rendered from the captured log)

![figure](images/fig03.png)

-sV winfs (rendered from the captured log)

![figure](images/fig04.png)

-sV portal (rendered from the captured log)

![figure](images/fig05.png)

-sV dns (rendered from the captured log)

![figure](images/fig06.png)

NSE linux (rendered from the captured log)

![figure](images/fig07.png)

NSE smb (rendered from the captured log)

![figure](images/fig08.png)

NSE web (rendered from the captured log)

![figure](images/fig09.png)

NSE dns (rendered from the captured log)

![figure](images/fig10.png)

NSE snmp (rendered from the captured log)

| Port | Banner | -sV | NSE | Disagreement |
|---|---|---|---|---|
| 21 | vsFTPd 3.0.5 (configured text) | vsftpd 2.0.8 or later | vsFTPd 3.0.5, anonymous | -sV vague |
| 22 | OpenSSH 9.6p1 Ubuntu-3ubuntu13.20 | same | auth methods, algorithms | None |
| 8080 | nginx/1.14.0 | nginx 1.14.0 | nginx/1.14.0 | None |
| 80/443 | Apache/2.4.58 | Apache 2.4.58 | /backup/, /docs/ | None |
| 139/445 | none | Samba 4.6.2 | dialects, signing not required | Real version is 4.19.5 |
| 53 | none | ISC BIND 9.18 | bind.version 9.18 (zone script returned nothing; dig AXFR worked) | None |
| 199 | none | SNMP multiplexer | - | None |
| 161/udp | - | - | net-snmp info | - |

| Service | CVE | CVSS | Applicability |
|---|---|---|---|
| nginx 1.14.0 | CVE-2021-23017 | 7.7 | Version affected; needs resolver directive, not configured |
| nginx 1.14.0 | CVE-2019-9511 | 7.5 | Version affected; needs HTTP/2, not enabled |
| vsftpd 3.0.5 | CVE-2021-3618 | 7.4 | Needs TLS; not enabled |
| OpenSSH 9.6p1 | CVE-2024-6387 | 8.1 | False positive: Ubuntu fixed it in 13.3; we have 13.20 |

![figure](images/fig11.png)

Lying banner test (rendered from the captured log)

With a fake "ProFTPD 1.3.5" banner, nc and -sV both believed it, but NSE ftp-syst still showed vsFTPd 3.0.5. Hiding nginx tokens left only "nginx".

Time: -sV about 94 s, NSE about 76 s; single banners took seconds. Strategy: -sV first, NSE behavioural checks to confirm, then package-level verification because banners and fingerprints can mislead.
