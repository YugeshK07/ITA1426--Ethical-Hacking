#!/bin/bash
# Task 1B: fixed CIS-style checklist, one PASS/FAIL per item.
S=/opt/lab/srv; R=/opt/lab/report/raw
chk(){ if eval "$3" >/dev/null 2>&1; then r=PASS; else r=FAIL; fi; printf '%-4s | %s | %s\n' "$1" "$r" "$2"; }
{
chk C01 "FTP anonymous login disabled"            "! grep -q '^anonymous_enable=YES' $S/vsftpd.conf"
chk C02 "SSH root login disabled"                 "! grep -q '^PermitRootLogin yes' $S/sshd.conf"
chk C03 "SSH password authentication disabled"    "! grep -q '^PasswordAuthentication yes' $S/sshd.conf"
chk C04 "SNMP default community not in use"       "! grep -q 'rocommunity public' $S/snmpd.conf"
chk C05 "SMB signing required"                    "grep -Eq 'server signing = (required|mandatory)' $S/smb.conf"
chk C06 "SMB guest access disabled"               "! grep -q 'guest ok = yes' $S/smb.conf"
chk C07 "DNS zone transfer restricted"            "! grep -q 'allow-transfer { any; }' $S/bind/named.conf"
chk C08 "Web directory listing disabled"          "! grep -q 'Options +Indexes' /etc/apache2/sites-available/000-default.conf"
chk C09 "No backup files in web root"             "! find $S/www -name '*.sql' -not -path '*dvwa*' | grep -q ."
chk C10 "Web server version is supported release" "! /opt/lab/nginx114/sbin/nginx -v 2>&1 | grep -q '/1\.14\.'"
chk C11 "HTTP redirected to HTTPS"                "ip netns exec kali curl -sI http://10.10.20.10/ | grep -q '^HTTP/1.1 30'"
chk C12 "HSTS header present"                     "ip netns exec kali curl -skI https://10.10.20.10/ | grep -qi strict-transport"
} > $R/t1_checklist.txt
