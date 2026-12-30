# Task 1 - Approaches to vulnerability identification

A: ad hoc review of listeners, configs and source. B: 12-item CIS-style checklist. C: automated pipeline (Nmap, Nuclei, NSE, ZAP, scoring script).

![figure](images/fig01.png)

Checklist result (rendered from the captured log)

![figure](images/fig02.png)

Manual review output (extract) (rendered from the captured log)

![figure](images/fig03.png)

Pipeline scored output (rendered from the captured log)

| ID | A Manual | B Checklist | C Pipeline |
|---|---|---|---|
| G1 | Found | Found | Found |
| G2 | Found | Found | Found |
| G3 | Found | Found | Found |
| G4 | Found | Found | Missed |
| G5 | Found | Found | Missed |
| G6 | Found | Found | Found |
| G7 | Found | Missed | Found |
| G8 | Found | Missed | Missed |
| G9 | Found | Found | Found |
| G10 | Found | Missed | Missed |
| G11 | Missed | Found | Found |
| G12 | Found | Missed | Found |
| G13 | Missed | Missed | Missed |
| Coverage | 11/13 = 84.6% | 8/13 = 61.5% | 8/13 = 61.5% |

| Criterion | Manual | Checklist | Pipeline |
|---|---|---|---|
| False positives | 0 observed | 0 false; 3 of 12 failures are unseeded hardening gaps | Yes, several (Task 6 verification) |
| Speed (human) | Slowest | Medium | Fastest to operate (448 s machine time) |
| Repeatability | Low | High | Highest |
| Documentation effort | High | Low | Very low |
| Skill needed | High | Low-medium | Low to run, medium to verify |

Bias: the reviewer who seeded the weaknesses also did the manual review, so A is optimistic. Human time was not measured. Pipeline false-positive rate by scanner is given in Task 6.

|  | Goal | Depth | Output |
|---|---|---|---|
| Vulnerability assessment (all three here) | Find and rank weaknesses | Broad, no exploitation | Scored list |
| Penetration test | Prove impact | Narrow and deep, exploits | Proof of access |
| Security audit (B is closest) | Check compliance to a standard | Control by control | Gap report |

The pipeline missed the DNS zone transfer (G4) and guest share (G5): its NSE scripts returned no output for them, although dig and smbclient confirm both. Silent script failure is a real limit of automation.

Custom in-house app: the pipeline has no signature for booking or report-ownership rules, so it missed G8 and G10. "No findings" must be read as "not assessed". Corrective measure: a manual business-logic review of every custom workflow.

Decision: use C for routine breadth plus A on custom code. Limit: no approach verified the weak password G13.
