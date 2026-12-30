#!/bin/bash
# Seeds the deliberately vulnerable services (ground truth G1-G12) and starts them.
L=/opt/lab/srv; mkdir -p $L; chmod 755 /opt/lab $L
# ---- linux-srv 10.10.10.10 : FTP (G1), SSH (G2), outdated nginx (G3), SNMP (G11)
mkdir -p $L/ftp/pub /var/run/vsftpd/empty /run/sshd
echo "Patient export (DUMMY DATA) - id,name,ward: 101,Test Patient,ICU" > $L/ftp/pub/patients.csv
chown -R root:root $L/ftp
cat > $L/vsftpd.conf <<C
listen=YES
anonymous_enable=YES
local_enable=YES
anon_root=$L/ftp
ftpd_banner=SentryCare FTP (vsFTPd 3.0.5)
secure_chroot_dir=/var/run/vsftpd/empty
seccomp_sandbox=NO
C
id nurse >/dev/null 2>&1 || useradd -m -s /bin/bash nurse; echo 'nurse:nurse123' | chpasswd
ssh-keygen -A >/dev/null
cat > $L/sshd.conf <<C
Port 22
PermitRootLogin yes
PasswordAuthentication yes
UsePAM yes
PidFile $L/sshd.pid
C
mkdir -p /opt/lab/nginx114/html; echo '<h1>SentryCare intranet</h1>' > /opt/lab/nginx114/html/index.html
sed -i 's/listen  *80;/listen 8080;/' /opt/lab/nginx114/conf/nginx.conf
printf 'agentaddress udp:161\nrocommunity public\nsysLocation SentryCare-ServerRoom\nsysContact it.admin@sentrycare.lab\n' > $L/snmpd.conf
ip netns exec linux /usr/sbin/vsftpd $L/vsftpd.conf &
ip netns exec linux /usr/sbin/sshd -f $L/sshd.conf
ip netns exec linux /opt/lab/nginx114/sbin/nginx
ip netns exec linux /usr/sbin/snmpd -C -c $L/snmpd.conf -Lf $L/snmpd.log -p $L/snmpd.pid
# ---- winfs 10.10.10.20 : SMB stand-in for the Windows file server (G5, G6). NOT real Windows.
mkdir -p $L/smb/records $L/smbw/{priv,lock,state,cache,pid} ; mkdir -p /run/samba/nmbd /var/lib/samba/private/msg.sock /var/log/samba
echo "DUMMY discharge summary - Test Patient - not real" > $L/smb/records/discharge_101.txt
chmod -R 755 $L/smb
cat > $L/smb.conf <<C
[global]
 netbios name = WINFS01
 workgroup = SENTRYCARE
 server string = Hospital File Server
 map to guest = Bad User
 server signing = disabled
 private dir = $L/smbw/priv
 lock directory = $L/smbw/lock
 state directory = $L/smbw/state
 cache directory = $L/smbw/cache
 pid directory = $L/smbw/pid
 log file = $L/smbw/log
[records]
 path = $L/smb/records
 guest ok = yes
 read only = yes
C
ip netns exec winfs /usr/sbin/smbd -D -s $L/smb.conf
ip netns exec winfs /usr/sbin/nmbd -D -s $L/smb.conf
# ---- dnsfs 10.10.20.20 : DNS with open zone transfer (G4)
mkdir -p $L/bind; chmod 777 $L/bind
cat > $L/bind/named.conf <<C
options { directory "$L/bind"; listen-on { any; }; allow-query { any; }; recursion no;
          pid-file "$L/bind/named.pid"; session-keyfile "$L/bind/session.key"; version "9.18"; };
zone "sentrycare.lab" { type master; file "$L/bind/db.sentrycare"; allow-transfer { any; }; };
C
cat > $L/bind/db.sentrycare <<'C'
$TTL 300
@       IN SOA ns1.sentrycare.lab. it.admin.sentrycare.lab. (2026123001 3600 600 86400 300)
@       IN NS  ns1
@       IN MX  10 mail
@       IN TXT "SentryCare Hospital Krishnagiri - contact: dr.priya@sentrycare.lab"
ns1     IN A 10.10.20.20
www     IN A 10.10.20.10
portal  IN A 10.10.20.10
mail    IN A 10.10.20.20
intranet IN A 10.10.10.10
files   IN A 10.10.10.20
C
ip netns exec dnsfs /usr/sbin/named -c $L/bind/named.conf -u root
# ---- portal 10.10.20.10 : patient portal (G7-G10, G12) + DVWA
cp -r /opt/lab/report/scripts/portal/. $L/www/ 
mkdir -p $L/www/backup $L/www/docs
sqlite3_init(){ rm -f $L/portal.db; php $L/www/init.php; chmod 666 $L/portal.db; }; sqlite3_init; chmod 777 $L
printf -- "-- DUMMY backup\nINSERT INTO users VALUES(1,'admin','admin','admin');\n" > $L/www/backup/db.sql
[ -e $L/www/dvwa ] || cp -r /opt/lab/DVWA $L/www/dvwa
cp $L/www/dvwa/config/config.inc.php.dist $L/www/dvwa/config/config.inc.php
sed -i "s/getenv('DB_SERVER') ?: '127.0.0.1'/'localhost'/" $L/www/dvwa/config/config.inc.php
chown -R www-data $L/www/dvwa
mkdir -p /run/mysqld; chown mysql /run/mysqld; (mysqld_safe --skip-networking >$L/mysqld.log 2>&1 &); sleep 6
mysql -e "create database if not exists dvwa; create user if not exists 'dvwa'@'localhost' identified by 'p@ssw0rd'; grant all on dvwa.* to 'dvwa'@'localhost';"
openssl req -x509 -newkey rsa:2048 -nodes -days 30 -subj /CN=portal.sentrycare.lab -keyout $L/tls.key -out $L/tls.crt 2>/dev/null
cat > /etc/apache2/sites-available/000-default.conf <<C
<VirtualHost *:80>
 DocumentRoot $L/www
 <Directory $L/www>
  Options +Indexes
  Require all granted
 </Directory>
</VirtualHost>
<VirtualHost *:443>
 DocumentRoot $L/www
 SSLEngine on
 SSLCertificateFile $L/tls.crt
 SSLCertificateKeyFile $L/tls.key
 <Directory $L/www>
  Options +Indexes
  Require all granted
 </Directory>
</VirtualHost>
C
a2enmod -q ssl >/dev/null
ip netns exec portal bash -c 'source /etc/apache2/envvars; /usr/sbin/apache2 -k start'
