# Task 3 - OSINT and social-engineering-aware footprinting

Dork strings: site:sentrycare.lab filetype:pdf | filetype:sql | intitle:"index of" | inurl:login | "@sentrycare.lab"

![figure](images/fig01.png)

Dork-equivalent results (rendered from the captured log)

![figure](images/fig02.png)

Entity graph (Graphviz, not a Maltego export)

![figure](images/fig03.png)

Recon-ng workspace report (real tool export)

|  | Dork filters | Entity graph | Recon-ng |
|---|---|---|---|
| Entities | PDF, SQL file, listing, login, 3 emails, comment | Links domain, hosts, IPs, people, files | 6 hosts, 3 contacts (entered by hand) |
| Pivoting | Flat list | Best | Scriptable between modules |
| Time | 0.4 s on the mirror | Script run; not timed | Seconds; whois module failed (no internet) |
| Client report | Needs explanation | Clearest | Technical tables |
| Found only here | Exposed SQL file and HTML comment | PDF author linked to IT admin | intranet/files/ns1 names by brute force |

A phishing builder could write to it.admin@ posing as the Medical Superintendent, using the PDF author name and WINFS01 to sound internal. Countermeasure: strip document metadata and limit public staff details, with awareness training. On the real hospital, profiling named staff, downloading the backup file or testing found emails would need separate written authorisation (personal data). Decision: Recon-ng for repeatable harvesting plus a graph for reporting; Maltego itself was not evaluated.
