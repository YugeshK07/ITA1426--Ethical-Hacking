#!/bin/bash
# Task 3: (A) dork-equivalent filters over a mirror of the lab site, (B) entity graph, (C) Recon-ng.
R=/opt/lab/report/raw; K="ip netns exec kali"; rm -rf /tmp/mirror; mkdir -p /tmp/mirror; cd /tmp/mirror
s=$(date +%s.%N)
$K wget -q -r -l2 -np -X /dvwa http://10.10.20.10/
$K wget -q -r -l1 -np http://10.10.20.10/backup/ 
{ echo "# site:sentrycare.lab filetype:pdf"; find . -name '*.pdf'; python3 -c "from pypdf import PdfReader as P;m=P('10.10.20.10/docs/visiting-hours.pdf').metadata;print('Author:',m.author,'| Creator:',m.creator)"
echo "# site:sentrycare.lab filetype:sql"; find . -name '*.sql'
echo '# site:sentrycare.lab intitle:"index of"'; grep -rl '<title>Index of' .
echo "# site:sentrycare.lab inurl:login"; find . -name 'login*'
echo '# site:sentrycare.lab "@sentrycare.lab"'; grep -rhoE '[a-z.]+@sentrycare\.lab' . | sort -u
echo "# HTML comments"; grep -rho '<!--.*-->' . ; } > $R/t3_dork.txt 2>&1
echo "dork_seconds $(echo "$(date +%s.%N)-$s"|bc)" > $R/t3_times.txt
