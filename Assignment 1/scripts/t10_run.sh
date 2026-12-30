#!/bin/bash
# Task 10: add cloud stand-in (moto) and 10 pump stand-ins on 10.10.30.0/24, then re-test.
R=/opt/lab/report/raw; S=/opt/lab/report/scripts; K="ip netns exec kali"
ip link add brnew type bridge; ip link set brnew up
ip netns add iot; ip netns add cloud
for p in "router eth2 10.10.30.1" "cloud eth0 10.10.30.10" "iot eth0 10.10.30.101"; do set -- $p
  ip link add $1-$2 type veth peer name $2 netns $1; ip link set $1-$2 master brnew up; ip -n $1 addr add $3/24 dev $2; ip -n $1 link set $2 up; ip -n $1 link set lo up; done
for i in $(seq 102 110); do ip -n iot addr add 10.10.30.$i/24 dev eth0; done
ip -n cloud route add default via 10.10.30.1; ip -n iot route add default via 10.10.30.1
ip netns exec iot python3 $S/t10_assets.py > /tmp/iot.log 2>&1 &
ip netns exec cloud moto_server -H 0.0.0.0 -p 5000 > /tmp/moto.log 2>&1 &
sleep 8
# seed cloud misconfigurations
ip netns exec cloud python3 - <<'P'
import boto3,json
kw=dict(endpoint_url="http://127.0.0.1:5000",region_name="us-east-1",aws_access_key_id="test",aws_secret_access_key="test")
s3=boto3.client("s3",**kw); ec2=boto3.client("ec2",**kw); iam=boto3.client("iam",**kw)
s3.create_bucket(Bucket="sentrycare-reports"); s3.put_bucket_acl(Bucket="sentrycare-reports",ACL="public-read")
g=ec2.create_security_group(GroupName="portal-sg",Description="portal")["GroupId"]
ec2.authorize_security_group_ingress(GroupId=g,IpPermissions=[{"IpProtocol":"tcp","FromPort":22,"ToPort":22,"IpRanges":[{"CidrIp":"0.0.0.0/0"}]}])
iam.create_user(UserName="portal-deploy")
iam.put_user_policy(UserName="portal-deploy",PolicyName="all",PolicyDocument=json.dumps({"Version":"2012-10-17","Statement":[{"Effect":"Allow","Action":"*","Resource":"*"}]}))
P
$K ip route get 10.10.30.101 >/dev/null
echo "A-baseline (no scan):   $($K python3 $S/t10_monitor.py 20)" > $R/t10_pumps.txt
# Strategy A: Task 9 pipeline unchanged (fast nmap -sS -sV + vuln scripts + nuclei)
$K python3 $S/t10_monitor.py 90 > /tmp/monA & M=$!
s=$(date +%s)
$K nmap -sS -sV -T4 -p- 10.10.30.101-110 10.10.30.10 -oN $R/t10_A_nmap.txt >/dev/null 2>&1 &
N1=$!
printf 'http://10.10.30.%s\n' $(seq 101 110) > /tmp/pumps.txt
$K timeout 80 /opt/lab/bin/nuclei -t /opt/lab/nuclei-templates/http/technologies -t /opt/lab/nuclei-templates/http/exposures -l /tmp/pumps.txt -duc -ni -nc -c 100 -rl 1000 -timeout 3 -o $R/t10_A_nuclei.txt >/dev/null 2>&1 &
N2=$!
wait $M; wait $N1 $N2; echo "A-scan_seconds $(( $(date +%s)-s ))" >> $R/t10_pumps.txt
echo "A-unchanged pipeline:   $(cat /tmp/monA)" >> $R/t10_pumps.txt
# Strategy B: polite, one pump at a time, known ports only, no vuln scripts, cloud posture check added
sleep 5; $K python3 $S/t10_monitor.py 90 > /tmp/monB & M=$!
s=$(date +%s)
$K nmap -sT -p 80,443,502 --max-parallelism 1 --scan-delay 1s --max-rate 2 10.10.30.101-110 -oN $R/t10_B_nmap.txt >/dev/null 2>&1
for i in $(seq 101 110); do $K curl -s -m3 -D- http://10.10.30.$i/status; echo; sleep 1; done > $R/t10_B_banners.txt
echo "B-scan_seconds $(( $(date +%s)-s ))" >> $R/t10_pumps.txt
wait $M; echo "B-polite cadence:       $(cat /tmp/monB)" >> $R/t10_pumps.txt
$K python3 $S/t10_cloud_check.py > $R/t10_cloud.txt 2>&1
# Strategy C: three separately scoped streams = B's IoT stream + cloud stream + on-prem stream, each with own RoE
