# Task 6 - Automated vulnerability scanners

Nessus and OpenVAS were not run. The three scanners compared are Nuclei, Nmap NSE vuln and Nikto; this is a substitution and may lose marks against the brief. Exports are in the evidence zip.

![figure](images/fig01.png)

Nuclei run (rendered from the captured log)

![figure](images/fig02.png)

NSE vuln run (rendered from the captured log)

![figure](images/fig03.png)

Nikto run (rendered from the captured log)

| Scanner | Duration | CPU / peak RAM | Findings | Verified |
|---|---|---|---|---|
| Nuclei | 323 s | 98 s / 995 MB | 84 matches, mostly info | Real: FTP anon, SMB signing, backup listing, SMB shares, nginx EOL |
| Nmap NSE vuln | 360 s | 3 s / 76 MB | 1 vulnerability | 0 true: the 1 is false |
| Nikto | 26 s | 8 s / 38 MB | 10 lines over 3 targets | Most true; DEBUG verb and ETag inode notes are false |

| Severity (unique issue) | Nuclei | NSE vuln | Nikto (severity assigned by me) |
|---|---|---|---|
| Critical | 0 | 0 | 0 |
| High | 1 (false) | 1 (false) | 0 |
| Medium | 2 (true) | 0 | 2 (true: listings) |
| Low | 3 types (true) | 0 | 3 true, 2 false |

| False positive | Why |
|---|---|
| ftp-weak-credentials (high, 8 matches) | Anonymous login accepts any password for user ftp; same single issue as FTP anon |
| smb-v1-supported | SMB1 negotiation refused |
| minecraft-enum (2) | No Minecraft service |
| CVE-2011-3192 on nginx | Apache-only flaw |
| Nikto DEBUG verb | Apache returns the normal page |

![figure](images/fig04.png)

Verification evidence (rendered from the captured log)

Approximate false rate over non-informational issue types: Nuclei 2 of 7 (ftp-weak-credentials high; smb-v1 and minecraft are info extras), NSE 1 of 1, Nikto 2 of 7. Overlap by issue: all three 0; two tools: directory listing and missing anti-clickjacking header (Nuclei + Nikto); only one: FTP anon, SMB signing, SMB shares (Nuclei), cookie HttpOnly (Nikto), Range DoS claim (NSE).

## Custom Nuclei template

id: sentrycare-exposed-backup
info:
  name: SentryCare portal database backup exposed
  author: k-yugesh
  severity: high
  description: /backup/db.sql is downloadable without authentication.
http:
  - method: GET
    path: ["{{BaseURL}}/backup/db.sql"]
    matchers-condition: and
    matchers:
      - {type: status, status: [200]}
      - {type: word, words: ["INSERT INTO users"]}


![figure](images/fig05.png)

Custom template firing (rendered from the captured log)

![figure](images/fig06.png)

Solo versus all three in parallel (rendered from the captured log)

| Scanner (reduced set) | Solo, normal | Parallel, 512 kbit/s | Result lines |
|---|---|---|---|
| Nuclei | 327 s | 368 s | 32 to 31 |
| NSE | 47 s | 90 s | 8 to 8 |
| Nikto | 16 s | 128 s | 27 to 27 |

The test changes both bandwidth and concurrency, so their effects are not separated. Choice: Nuclei (broad, extensible), every high finding verified by hand. On slow links run scanners one at a time.
