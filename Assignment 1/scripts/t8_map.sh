#!/bin/bash
# Task 8: traceroute/mtr, nmap traceroute + OS guess, passive capture; then ICMP blocked.
R=/opt/lab/report/raw; K="ip netns exec kali"; H="10.10.10.1 10.10.10.10 10.10.10.20 10.10.20.10 10.10.20.20"
run(){ { for h in $H; do echo "### traceroute $h"; $K traceroute -n -w1 -q1 -m5 $h; done; $K mtr -rn -c3 10.10.20.10; } > $R/t8_trace$1.txt 2>&1
  $K nmap -O --traceroute 10.10.10.0/24 10.10.20.0/24 --exclude 10.10.10.5 -oN $R/t8_nmap$1.txt >/dev/null 2>&1; }
passive(){ $K tcpdump -i eth0 -n -l "arp or udp port 137 or udp port 138 or udp port 5353" > $R/t8_passive$1.txt 2>/dev/null & P=$!; sleep 1
  # normal background chatter of the lab hosts (not sent by the tester)
  for n in linux winfs; do ip -n $n neigh flush all; ip netns exec $n ping -c1 -W1 10.10.10.1 >/dev/null 2>&1; done
  pkill -x nmbd; ip netns exec winfs /usr/sbin/nmbd -D -s /opt/lab/srv/smb.conf; sleep 45; kill $P; wait $P 2>/dev/null; }
ip -n kali neigh flush all; passive ""; run ""
for n in router linux winfs dnsfs portal; do ip netns exec $n iptables -A INPUT -p icmp -j DROP; ip netns exec $n iptables -A OUTPUT -p icmp -j DROP; ip netns exec $n iptables -A FORWARD -p icmp -j DROP; done
run _noicmp; passive _noicmp
$K nmap -Pn -p 21,22,53,80,443,445,8080 10.10.10.0/24 10.10.20.0/24 --exclude 10.10.10.5 --open -oN $R/t8_fallback.txt >/dev/null 2>&1
for n in router linux winfs dnsfs portal; do ip netns exec $n iptables -F; done
