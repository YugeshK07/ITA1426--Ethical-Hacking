#!/bin/bash
# Task 1C: automated pipeline  discovery -> service scan -> Nuclei + NSE + ZAP -> scored CSV (no manual steps)
R=/opt/lab/report/raw/pipeline; mkdir -p $R; K="ip netns exec kali"; s=$(date +%s)
$K nmap -sn 10.10.10.0/24 10.10.20.0/24 --exclude 10.10.10.5,10.10.10.1,10.10.20.1 -oG - | awk '/Status: Up/{print $2}' > $R/hosts.txt
$K nmap -sS -sV -p- -iL $R/hosts.txt -oX $R/services.xml -oN $R/services.txt >/dev/null
python3 - <<'P' > $R/targets.txt
import xml.etree.ElementTree as E
for h in E.parse('/opt/lab/report/raw/pipeline/services.xml').findall('host'):
    ip=h.find('address').get('addr')
    for p in h.iter('port'):
        if p.find('state').get('state')!='open': continue
        n=p.find('service').get('name'); po=p.get('portid')
        if n.startswith('http'): print(('https://' if po=='443' else 'http://')+ip+':'+po)
        else: print(ip+':'+po)
P
$K /opt/lab/bin/nuclei -t /opt/lab/nuclei-templates -l $R/targets.txt -duc -ni -nc -etags dos,fuzz,bruteforce,intrusive -rl 1000 -c 100 -timeout 5 -silent -jsonl-export $R/nuclei.jsonl >/dev/null 2>&1
$K nmap -p 21,22,53,139,445,8080 --script ftp-anon,smb2-security-mode,smb-enum-shares,dns-zone-transfer --script-args dns-zone-transfer.domain=sentrycare.lab -iL $R/hosts.txt -oN $R/nse.txt >/dev/null
$K nmap -sU -p 161 --script snmp-info -iL $R/hosts.txt -oN $R/nse_snmp.txt >/dev/null
$K /opt/lab/zap/ZAP_2.16.1/zap.sh -cmd -silent -autorun /opt/lab/report/scripts/zap.yaml >$R/zap.log 2>&1
python3 /opt/lab/report/scripts/score_pipeline.py > $R/scored.csv
echo "pipeline_seconds $(( $(date +%s)-s ))" > $R/time.txt
