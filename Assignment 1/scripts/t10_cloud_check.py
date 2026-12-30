# Cloud posture check (CSPM-lite) against the local moto AWS emulator.
import boto3, json
kw=dict(endpoint_url="http://10.10.30.10:5000",region_name="us-east-1",aws_access_key_id="test",aws_secret_access_key="test")
s3=boto3.client("s3",**kw); ec2=boto3.client("ec2",**kw); iam=boto3.client("iam",**kw)
for b in s3.list_buckets()["Buckets"]:
    n=b["Name"]
    for g in s3.get_bucket_acl(Bucket=n)["Grants"]:
        if g["Grantee"].get("URI","").endswith("AllUsers"): print("HIGH  S3 bucket publicly readable:",n)
    try: s3.get_bucket_encryption(Bucket=n)
    except Exception: print("MED   S3 default encryption not configured:",n)
for g in ec2.describe_security_groups()["SecurityGroups"]:
    for p in g["IpPermissions"]:
        if any(r["CidrIp"]=="0.0.0.0/0" for r in p.get("IpRanges",[])) and p.get("FromPort") in (22,3389,3306): print(f"HIGH  Security group {g['GroupName']} opens port {p['FromPort']} to 0.0.0.0/0")
for u in iam.list_users()["Users"]:
    for pn in iam.list_user_policies(UserName=u["UserName"])["PolicyNames"]:
        d=iam.get_user_policy(UserName=u["UserName"],PolicyName=pn)["PolicyDocument"]
        if any(s.get("Action")=="*" and s.get("Resource")=="*" for s in d["Statement"]): print("HIGH  IAM user has full *:* policy:",u["UserName"])
    if not iam.list_mfa_devices(UserName=u["UserName"])["MFADevices"]: print("MED   IAM user without MFA:",u["UserName"])
