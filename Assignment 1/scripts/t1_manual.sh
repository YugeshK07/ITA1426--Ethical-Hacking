#!/bin/bash
# Task 1A: ad hoc review - "log in" to each host and look around.
R=/opt/lab/report/raw
{ for h in linux winfs dnsfs portal; do echo "=== $h: listening services"; ip netns exec $h ss -lntup | awk 'NR>1{print $1,$5,$7}'; done
echo "=== linux: ftp config"; cat /opt/lab/srv/vsftpd.conf; ls -lR /opt/lab/srv/ftp
echo "=== linux: ssh config"; cat /opt/lab/srv/sshd.conf
echo "=== linux: web server version"; /opt/lab/nginx114/sbin/nginx -v 2>&1
echo "=== winfs: share config"; cat /opt/lab/srv/smb.conf
echo "=== dnsfs: named.conf"; cat /opt/lab/srv/bind/named.conf
echo "=== portal: web root"; find /opt/lab/srv/www -maxdepth 2 -not -path '*dvwa*'
echo "=== portal: source"; cat /opt/lab/srv/www/{login,report,search,book}.php; } > $R/t1_manual.txt 2>&1
