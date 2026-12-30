#!/bin/bash
# Task 5: manual banners, -sV, NSE against every open port from Task 4.
R=/opt/lab/report/raw; K="ip netns exec kali"
{ for p in 21 22; do echo "### nc 10.10.10.10 $p"; (sleep 3) | $K nc -w4 10.10.10.10 $p | head -2; done
  for x in "10.10.10.10 8080" "10.10.20.10 80"; do echo "### HEAD $x"; printf 'HEAD / HTTP/1.0\r\n\r\n' | $K nc -w4 $x; done
  echo "### HEAD 10.10.20.10 443 (openssl)"; printf 'HEAD / HTTP/1.0\r\n\r\n' | $K openssl s_client -quiet -connect 10.10.20.10:443 2>/dev/null
  for x in "10.10.10.20 139" "10.10.10.20 445" "10.10.20.20 53" "10.10.10.10 199"; do echo "### nc $x"; o=$( (sleep 3) | $K nc -w4 $x | head -c 200 | strings); echo "${o:-(no banner)}"; done; } > $R/t5_banners.txt 2>&1
s=$(date +%s.%N)
$K nmap -sV -p 21,22,199,8080 10.10.10.10 -oN $R/t5_sV_linux.txt >/dev/null
$K nmap -sV -p 139,445 10.10.10.20 -oN $R/t5_sV_winfs.txt >/dev/null
$K nmap -sV -p 80,443 10.10.20.10 -oN $R/t5_sV_portal.txt >/dev/null
$K nmap -sV -p 53 10.10.20.20 -oN $R/t5_sV_dns.txt >/dev/null
echo "sV_seconds $(echo "$(date +%s.%N)-$s"|bc)" > $R/t5_times.txt; s=$(date +%s.%N)
$K nmap -p 21,22,8080 --script ftp-anon,ftp-syst,ssh-auth-methods,ssh2-enum-algos,http-title,http-server-header 10.10.10.10 -oN $R/t5_nse_linux.txt >/dev/null
$K nmap -p 445 --script smb-protocols,smb2-security-mode,smb-enum-shares 10.10.10.20 -oN $R/t5_nse_smb.txt >/dev/null
$K nmap -p 80,443 --script http-enum,http-title,http-server-header,ssl-cert,http-git 10.10.20.10 -oN $R/t5_nse_web.txt >/dev/null
$K nmap -p 53 --script dns-zone-transfer,dns-nsid --script-args dns-zone-transfer.domain=sentrycare.lab 10.10.20.20 -oN $R/t5_nse_dns.txt >/dev/null
$K nmap -sU -p 161 --script snmp-info,snmp-sysdescr 10.10.10.10 -oN $R/t5_nse_snmp.txt >/dev/null
echo "nse_seconds $(echo "$(date +%s.%N)-$s"|bc)" >> $R/t5_times.txt
# Re-banded service test: nginx hides version, FTP lies
sed -i 's/^http {/http { server_tokens off;/' /opt/lab/nginx114/conf/nginx.conf; sed -i 's/^ftpd_banner=.*/ftpd_banner=ProFTPD 1.3.5 Server/' /opt/lab/srv/vsftpd.conf
ip netns exec linux /opt/lab/nginx114/sbin/nginx -s reload; pkill -x vsftpd; ip netns exec linux /usr/sbin/vsftpd /opt/lab/srv/vsftpd.conf & sleep 2
{ echo "### nc 21"; (sleep 2)|$K nc -w3 10.10.10.10 21; echo "### HEAD 8080"; printf 'HEAD / HTTP/1.0\r\n\r\n'|$K nc -w3 10.10.10.10 8080; $K nmap -sV -p 21,8080 10.10.10.10; $K nmap -p 21 --script ftp-syst,ftp-anon 10.10.10.10; } > $R/t5_reband.txt 2>&1
sed -i 's/http { server_tokens off;/http {/' /opt/lab/nginx114/conf/nginx.conf; sed -i 's/^ftpd_banner=.*/ftpd_banner=SentryCare FTP (vsFTPd 3.0.5)/' /opt/lab/srv/vsftpd.conf
ip netns exec linux /opt/lab/nginx114/sbin/nginx -s reload; pkill -x vsftpd; ip netns exec linux /usr/sbin/vsftpd /opt/lab/srv/vsftpd.conf &
sleep 1
