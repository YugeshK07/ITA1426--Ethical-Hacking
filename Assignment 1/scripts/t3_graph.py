# Entity graph built from the collected findings. Drawn with Graphviz - this is NOT a Maltego export.
import subprocess,re
g=['digraph G{rankdir=LR; node[fontname=Helvetica,fontsize=11,style=filled,fillcolor=lightgrey,shape=box]; edge[fontsize=9]']
def e(a,b,l,c): g.append(f'"{a}" -> "{b}" [label="{l}"]; "{b}"[fillcolor="{c}"]')
d='sentrycare.lab'; g.append(f'"{d}"[fillcolor=orange]')
for h,ip in [('portal','10.10.20.10'),('www','10.10.20.10'),('mail','10.10.20.20'),('ns1','10.10.20.20'),('intranet','10.10.10.10'),('files','10.10.10.20')]:
    e(d,f'{h}.{d}','DNS name','lightblue'); e(f'{h}.{d}',ip,'A record','palegreen')
for n,m in [('Dr. Priya Raman','dr.priya@'),('Arun Kumar (IT Admin)','it.admin@'),('Lakshmi S (HR)','hr@')]:
    e(d,m+d,'email','khaki'); e(m+d,n,'person','pink')
e(f'portal.{d}','/backup/db.sql','exposed file','tomato'); e(f'portal.{d}','visiting-hours.pdf','document','tomato'); e('visiting-hours.pdf','Arun Kumar (IT Admin)','metadata author','pink'); e('visiting-hours.pdf','WINFS01','metadata creator','lightblue')
open('/tmp/g.dot','w').write('\n'.join(g)+'}')
subprocess.run(['dot','-Tpng','-Gdpi=130','/tmp/g.dot','-o','/opt/lab/report/img/t3_entity_graph.png'])
