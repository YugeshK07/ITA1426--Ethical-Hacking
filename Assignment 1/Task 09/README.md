# Task 9 - Integrated assessment and prioritisation

CVSS for configuration and application findings are my estimates; CVE scores are from NVD-based sources. F11 and F12 need features that are not enabled, so likelihood is 1. Method C = CVSS x (0.4 + 0.6 x E), where E is 1.0 if shown in the lab, 0.7 if public tooling exists, and about the published EPSS for CVEs (0.42, 0.08; third-party figures, dates vary).

| ID | Finding | Task | CVSS (A) | L x I (B) | C |
|---|---|---|---|---|---|
| F01 | SQL injection login (portal) | 7 | 9.8 | 5x5=25 | 9.8 |
| F02 | Weak SSH password nurse | 1 | 8.8 | 4x4=16 | 8.8 |
| F03 | IDOR medical reports | 7 | 6.5 | 5x5=25 | 6.5 |
| F04 | Database backup exposed | 6,7 | 7.5 | 5x5=25 | 7.5 |
| F05 | SMB guest share with records | 5 | 7.5 | 4x5=20 | 7.5 |
| F06 | Anonymous FTP patient file | 5,6 | 7.5 | 4x4=16 | 7.5 |
| F07 | DNS zone transfer | 2 | 5.3 | 4x2=8 | 5.3 |
| F08 | SNMP public | 5 | 5.3 | 3x2=6 | 4.3 |
| F09 | Reflected XSS | 7 | 6.1 | 3x3=9 | 6.1 |
| F10 | Booking logic flaw | 7 | 5.3 | 4x3=12 | 5.3 |
| F11 | nginx CVE-2021-23017 | 5 | 7.7 | 1x3=3 | 5.0 |
| F12 | nginx CVE-2019-9511 | 5 | 7.5 | 1x3=3 | 3.4 |
| F13 | SSH root/password login | 1,5 | 5.3 | 3x4=12 | 4.3 |
| F14 | SMB signing not required | 5,6 | 5.9 | 2x3=6 | 4.8 |
| F15 | DVWA default credentials | 7 | 9.8 | 5x3=15 | 9.8 |
| F16 | No HTTPS redirect / self-signed | 7 | 5.9 | 2x4=8 | 3.4 |
| F17 | Missing security headers, cookie flags | 7 | 4.3 | 3x2=6 | 2.5 |
| F18 | Directory listing / version leak | 2,7,8 | 5.3 | 4x2=8 | 4.3 |

### A CVSS only - full ranked list

1. F01 (9.8); 2. F15 (9.8); 3. F02 (8.8); 4. F11 (7.7); 5. F04 (7.5); 6. F05 (7.5); 7. F06 (7.5); 8. F12 (7.5); 9. F03 (6.5); 10. F09 (6.1); 11. F14 (5.9); 12. F16 (5.9); 13. F07 (5.3); 14. F08 (5.3); 15. F10 (5.3); 16. F13 (5.3); 17. F18 (5.3); 18. F17 (4.3)

### B Risk matrix - full ranked list

1. F01 (25); 2. F03 (25); 3. F04 (25); 4. F05 (20); 5. F02 (16); 6. F06 (16); 7. F15 (15); 8. F10 (12); 9. F13 (12); 10. F09 (9); 11. F07 (8); 12. F16 (8); 13. F18 (8); 14. F08 (6); 15. F14 (6); 16. F17 (6); 17. F11 (3); 18. F12 (3)

### C Exploit-informed - full ranked list

1. F01 (9.8); 2. F15 (9.8); 3. F02 (8.8); 4. F04 (7.5); 5. F05 (7.5); 6. F06 (7.5); 7. F03 (6.5); 8. F09 (6.1); 9. F07 (5.3); 10. F10 (5.3); 11. F11 (5.0); 12. F14 (4.8); 13. F08 (4.3); 14. F13 (4.3); 15. F18 (4.3); 16. F16 (3.4); 17. F12 (3.4); 18. F17 (2.5)

| Rank | A | B | C |
|---|---|---|---|
| 1 | F01 SQL injection login (portal) | F01 SQL injection login (portal) | F01 SQL injection login (portal) |
| 2 | F15 DVWA default credentials | F03 IDOR medical reports | F15 DVWA default credentials |
| 3 | F02 Weak SSH password nurse | F04 Database backup exposed | F02 Weak SSH password nurse |
| 4 | F11 nginx CVE-2021-23017 | F05 SMB guest share with records | F04 Database backup exposed |
| 5 | F04 Database backup exposed | F02 Weak SSH password nurse | F05 SMB guest share with records |
| 6 | F05 SMB guest share with records | F06 Anonymous FTP patient file | F06 Anonymous FTP patient file |
| 7 | F06 Anonymous FTP patient file | F15 DVWA default credentials | F03 IDOR medical reports |
| 8 | F12 nginx CVE-2019-9511 | F10 Booking logic flaw | F09 Reflected XSS |
| 9 | F03 IDOR medical reports | F13 SSH root/password login | F07 DNS zone transfer |
| 10 | F09 Reflected XSS | F09 Reflected XSS | F10 Booking logic flaw |

Disagreement 1: IDOR (F03) is moderate by CVSS but top tier in the risk matrix because it exposes patient records. Disagreement 2: nginx CVE-2021-23017 (F11) ranks high by CVSS but drops in B and C because the resolver is not configured.

![figure](images/fig01.png)

Pipeline and one-week time budget

| Decision | Justification | What if not |
|---|---|---|
| Use risk matrix (B) as final ranking, with C as tie-break | Reflects patient data impact | CVSS alone over-ranks unreachable CVEs |
| SYN scan as default | Fast, full port range | Without root use -sT |
| Verify every high finding | 2 high scanner findings were false | False alarms in the audit |
| Manual review of custom app | Scanners missed G8, G10 | Patient data flaw stays hidden |
| Confirm versions beyond banners | Fake FTP banner fooled -sV | Wrong CVE mapping |
| Targeted UDP with retries | Loss inflates open\|filtered | SNMP missed or noise |
| Passive mapping as cross-check only | It saw 2 of 5 machines | Incomplete inventory |
| Run scanners sequentially on slow links | Parallel runs were slower | Long windows, possible misses |

## Executive summary

The assessment found 18 findings. The most serious are on the patient portal: login bypass by SQL injection, any patient able to read another's report, and a downloadable database backup. A weak SSH password and guest or anonymous file access expose further data. These should be fixed before the NABH/ISO 27001 audit. Accuracy limit: one high-severity item (the weak password) was not detected by any of the three approaches and was known only from the seeded ground truth.

| Priority | Remediation | Fixes |
|---|---|---|
| 1 | Parameterised queries and output encoding | F01, F09 |
| 2 | Server-side ownership checks and booking validation | F03, F10 |
| 3 | Remove backup files, disable listing, change default logins | F04, F15, F18 |
| 4 | Strong passwords, SSH keys only, no root login | F02, F13 |
| 5 | Disable anonymous FTP and guest SMB, require signing, restrict AXFR and SNMP | F05-F08, F14 |
