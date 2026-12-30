#!/bin/bash
# Task 4: -sT, -sS, -sU and timing templates, all from the kali namespace. Plus packet capture and loss test.
R=/opt/lab/report/raw; K="ip netns exec kali"; T="10.10.10.10 10.10.10.20 10.10.20.10 10.10.20.20"
$K nmap -sn 10.10.10.0/24 10.10.20.0/24 -oN $R/t4_discovery.txt >/dev/null
$K nmap -sT -p- --reason $T -oN $R/t4_sT.txt >/dev/null
$K nmap -sS -p- --reason $T -oN $R/t4_sS.txt >/dev/null
$K nmap -sU -p 53,67,69,123,137,138,161,500,1900,5353 --reason $T -oN $R/t4_sU.txt >/dev/null
for t in 2 3 4; do $K nmap -sS -T$t -p 1-200 10.10.10.10 -oN $R/t4_T$t.txt >/dev/null; done
# firewalled (filtered) port behaviour
ip netns exec linux iptables -A INPUT -p tcp --dport 22 -j DROP
for s in sT sS; do $K nmap -$s -p 21,22,23 --reason 10.10.10.10 -oN $R/t4_filtered_$s.txt >/dev/null; done
ip netns exec linux iptables -F
# SYN vs connect packets on the wire
for s in sS sT; do $K tcpdump -i eth0 -w /tmp/$s.pcap "host 10.10.10.10 and tcp port 21" 2>/dev/null & P=$!; sleep 2
  $K nmap -$s -p 21 10.10.10.10 >/dev/null; sleep 2; kill $P; wait $P 2>/dev/null
  tshark -r /tmp/$s.pcap > $R/t4_pcap_$s.txt 2>/dev/null; cp /tmp/$s.pcap $R/t4_$s.pcap; done
# a logging firewall sees half-open SYNs too
ip netns exec linux iptables -A INPUT -p tcp --syn -j LOG --log-prefix "FW-SYN "
ip netns exec linux iptables -A INPUT -p tcp --syn
$K nmap -sS -p 21,22,8080 10.10.10.10 >/dev/null
ip netns exec linux iptables -L INPUT -v -n > $R/t4_fw_counter.txt; ip netns exec linux iptables -F
# 10% loss on the target's inbound and outbound path (netem unavailable, so iptables statistic)
udp(){ $K nmap -sU -p 53,123,137,138,161,500 $1 10.10.10.10 10.10.10.20 10.10.20.20 2>&1; }
udp "" > $R/t4_loss_base.txt
for n in linux winfs dnsfs; do ip netns exec $n iptables -A INPUT -m statistic --mode random --probability 0.10 -j DROP; ip netns exec $n iptables -A OUTPUT -m statistic --mode random --probability 0.10 -j DROP; done
for i in 1 2 3; do udp "--max-retries 0" > $R/t4_loss_r0_$i.txt; udp "--max-retries 6" > $R/t4_loss_r6_$i.txt; done
for n in linux winfs dnsfs; do ip netns exec $n iptables -F; done
