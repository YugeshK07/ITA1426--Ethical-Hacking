# Turns raw tool output into one severity-sorted CSV (unverified: false positives are kept on purpose).
import json,re,csv,sys
R='/opt/lab/report/raw/pipeline/'; rows={}
rank={'critical':9.5,'high':8.0,'medium':5.5,'low':3.0}
def add(sc,src,name,where): rows[(src,name,where)]=sc
for l in open(R+'nuclei.jsonl'):
    j=json.loads(l); s=j['info']['severity']; t=j['template-id']
    if s in rank or t=='nginx-eol' or t=='ssh-password-auth': add(rank.get(s,3.0),'nuclei',t,j.get('matched-at',''))
txt=open(R+'nse.txt').read()+open(R+'nse_snmp.txt').read()
for key,name,sc in [('Anonymous FTP login allowed','ftp-anon',5.5),('signing enabled but not required','smb-signing',5.5),('Anonymous access: READ','smb-guest-share',7.5),('dns-zone-transfer:','dns-zone-transfer',5.5),('snmp-info:','snmp-public',5.5)]:
    if key in txt: add(sc,'nse',name,'lab')
try:
    for s in json.load(open(R+'zap.json'))['site']:
        for a in s['alerts']:
            c={'3':8.0,'2':5.5,'1':3.0}.get(a['riskcode'])
            if c: add(c,'zap',a['alert'],a['instances'][0]['uri'])
except FileNotFoundError: pass
w=csv.writer(sys.stdout); w.writerow(['score','source','finding','location'])
for (src,n,wh),sc in sorted(rows.items(),key=lambda x:-x[1]): w.writerow([sc,src,n,wh])
