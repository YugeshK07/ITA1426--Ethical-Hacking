#!/bin/bash
# Task 2: passive / semi-passive / active, with timestamps and target-side log evidence.
R=/opt/lab/report/raw; K="ip netns exec kali"; ts(){ echo "[$(date +%T.%3N)] \$ $*"; }
{ ts "whois sentrycare.lab"; timeout 20 whois sentrycare.lab 2>&1 | head -8
  ts "dig sentrycare.lab (public resolver view)"; timeout 10 dig +time=3 +tries=1 sentrycare.lab 2>&1 | head -12; } > $R/t2_passive.txt
: > /var/log/apache2/access.log
{ ts "single page load"; $K curl -sD- http://10.10.20.10/ ; ts "page: team.html"; $K curl -s http://10.10.20.10/team.html
  ts "TLS certificate"; echo | $K openssl s_client -connect 10.10.20.10:443 2>/dev/null | openssl x509 -noout -subject -issuer -dates; } > $R/t2_semi.txt
{ echo "--- target web log after semi-passive"; cat /var/log/apache2/access.log; } >> $R/t2_semi.txt
for n in dnsfs portal linux winfs; do ip netns exec $n iptables -A INPUT -s 10.10.10.5; done
{ ts "nmap -sn"; $K nmap -sn 10.10.10.0/24 10.10.20.0/24
  ts "dig axfr"; $K dig axfr sentrycare.lab @10.10.20.20
  ts "banner"; (sleep 2) | $K nc -w3 10.10.10.10 22
  ts "nmap -sV top ports on public host"; $K nmap -sV --top-ports 100 10.10.20.10; } > $R/t2_active.txt 2>&1
{ for n in dnsfs portal linux winfs; do echo "--- $n: packets from attacker counted by firewall"; ip netns exec $n iptables -L INPUT -v -n | tail -n +3; ip netns exec $n iptables -F; done; } > $R/t2_detect.txt
