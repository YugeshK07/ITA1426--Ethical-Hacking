#!/bin/bash
# Task 7: Nikto, ZAP automation (spider + active scan), manual HTTP review.
R=/opt/lab/report/raw; K="ip netns exec kali"; U=http://10.10.20.10
$K nikto -h $U -nointeractive -ask no -maxtime 240s -o $R/t7_nikto.htm -Format htm > $R/t7_nikto.txt 2>&1
cat > /tmp/zap.yaml <<Y
env:
  contexts: [{name: portal, urls: ["$U"], excludePaths: ["$U/dvwa/logout.*","$U/dvwa/setup.*","$U/dvwa/security.*"]}]
jobs:
  - {type: spider, parameters: {maxDuration: 2}}
  - {type: passiveScan-wait, parameters: {maxDuration: 2}}
  - {type: activeScan, parameters: {maxScanDurationInMins: 6}}
  - {type: report, parameters: {template: traditional-html, reportDir: $R, reportFile: t7_zap.html}}
  - {type: report, parameters: {template: traditional-json, reportDir: $R, reportFile: t7_zap.json}}
Y
s=$(date +%s); $K /opt/lab/zap/ZAP_2.16.1/zap.sh -cmd -silent -autorun /tmp/zap.yaml > $R/t7_zap.log 2>&1; echo "zap_seconds $(( $(date +%s)-s ))" > $R/t7_times.txt
q(){ echo "\$ $*"; $K "$@" 2>&1 | head -25; echo; }
{ q curl -sI $U/login.php
  q curl -s -D- -o /dev/null -d "u=admin' --&p=x" $U/login.php
  q curl -s -c /tmp/c -o /dev/null -d 'u=ravi&p=ravi@123' $U/login.php
  q curl -s -b /tmp/c "$U/report.php?id=2"
  q curl -s "$U/search.php?q=<script>alert(1)</script>"
  q curl -s -d 'date=2001-01-01&fee=-500' $U/book.php
  q curl -s $U/backup/db.sql; } > $R/t7_manual.txt
