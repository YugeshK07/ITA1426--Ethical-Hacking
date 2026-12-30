# Topology diagrams (one per mapping technique), lab ground truth, and the assessment pipeline.
import subprocess
def dot(name,body):
    subprocess.run(['dot','-Tpng','-Gdpi=120','-o',f'/opt/lab/report/img/{name}.png'],input=('graph G{rankdir=LR;node[shape=box,style="rounded,filled",fillcolor=white,fontname=Helvetica,fontsize=11];'+body+'}').encode())
K='k[label="kali (tester)\\n10.10.10.5",fillcolor=orange];'
dot('t8_truth',K+'r[label="router\\n10.10.10.1 | 10.10.20.1",fillcolor=lightblue]; i[label="internal switch\\n10.10.10.0/24",shape=ellipse]; d[label="DMZ switch\\n10.10.20.0/24",shape=ellipse]; k--i; l[label="linux\\n10.10.10.10"]; w[label="winfs\\n10.10.10.20"]; p[label="portal\\n10.10.20.10"]; n[label="dnsfs\\n10.10.20.20"]; i--l; i--w; i--r; r--d; d--p; d--n')
dot('t8_trace',K+'r[label="10.10.10.1 (hop 1)"]; k--r; l[label="10.10.10.10\\n1 hop"]; w[label="10.10.10.20\\n1 hop"]; p[label="10.10.20.10\\n2 hops"]; n[label="10.10.20.20\\n2 hops"]; k--l; k--w; r--p; r--n')
dot('t8_nmap',K+'r[label="router 10.10.10.1 and 10.10.20.1\\n(listed as 2 separate hosts)\\nOS guess Linux 2.6"]; k--r; l[label="10.10.10.10\\n21,22,199,8080"]; w[label="10.10.10.20\\n139,445"]; p[label="10.10.20.10\\n80,443"]; n[label="10.10.20.20\\n53"]; k--l; k--w; r--p; r--n')
dot('t8_passive',K+'r[label="10.10.10.1\\nMAC seen via ARP"]; w[label="10.10.10.20 (WINFS01)\\nNetBIOS broadcasts"]; k--r; k--w; m[label="NOT SEEN:\\n10.10.10.10, 10.10.20.10, 10.10.20.20",style=dashed]')
dot('t9_pipeline','a[label="Recon / OSINT\\nDay 1"]; b[label="Port scanning\\nDay 2"]; c[label="Enumeration + CVE map\\nDay 2-3"]; d[label="Vuln + web scanning\\nDay 3-4"]; e[label="Manual verification\\n+ scoring  Day 5"]; f[label="Report\\nDay 6-7"]; a--b--c--d--e--f[dir=forward]')
