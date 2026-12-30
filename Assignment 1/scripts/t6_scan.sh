#!/bin/bash
# Task 6: Nuclei, Nmap NSE "vuln" category, Nikto (stand-ins: Nessus and OpenVAS could not be run here).
R=/opt/lab/report/raw; K="ip netns exec kali"; S=/opt/lab/report/scripts
URLS="http://10.10.20.10 https://10.10.20.10 http://10.10.10.10:8080"; NET="10.10.10.10:21 10.10.10.10:22 10.10.10.20:445 10.10.20.20:53 10.10.10.10:161"
printf '%s\n' $URLS $NET > /tmp/targets.txt
N="/opt/lab/bin/nuclei -t /opt/lab/nuclei-templates -l /tmp/targets.txt -duc -ni -nc -etags dos,fuzz,bruteforce,intrusive -rl 1000 -c 100 -timeout 5"
V="nmap -sV --script vuln and not dos and not intrusive -p 21,22,80,139,443,445,8080 10.10.10.10 10.10.10.20 10.10.20.10"
nik(){ for u in $URLS; do $K nikto -h $u -nointeractive -maxtime 120s -ask no; done; }
tm(){ /usr/bin/env python3 -c 'import sys,time,subprocess,resource
t=time.time();subprocess.run(sys.argv[2:],stdout=open(sys.argv[1]+".out","w"),stderr=subprocess.STDOUT)
r=resource.getrusage(resource.RUSAGE_CHILDREN)
print(f"{sys.argv[1]} wall={time.time()-t:.0f}s cpu={r.ru_utime+r.ru_stime:.0f}s peakRSS={r.ru_maxrss//1024}MB")' "$@"; }
export -f nik; export URLS K
run(){ tm $R/t6_nuclei$1 $K $N -jsonl-export $R/t6_nuclei$1.jsonl; }
run2(){ tm $R/t6_nse$1 $K nmap -sV --script "vuln and not dos and not intrusive" -p 21,22,80,139,443,445,8080 10.10.10.10 10.10.10.20 10.10.20.10; }
run3(){ tm $R/t6_nikto$1 bash -c nik; }
run "" ; run2 ""; run3 ""
$K /opt/lab/bin/nuclei -t $S/templates/sentrycare-exposed-backup.yaml -u http://10.10.20.10 -duc -ni -nc > $R/t6_custom.txt 2>&1
# constrained link: 512 kbit/s on the attacker's interface and its bridge port, all three in parallel
$K tc qdisc add dev eth0 root tbf rate 512kbit burst 16kbit latency 400ms
tc qdisc add dev kali-eth0 root tbf rate 512kbit burst 16kbit latency 400ms
run _lowbw & run2 _lowbw & run3 _lowbw & wait
$K tc qdisc del dev eth0 root; tc qdisc del dev kali-eth0 root
