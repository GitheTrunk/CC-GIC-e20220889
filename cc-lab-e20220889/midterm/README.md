# Midterm Practical Exam — Variant 1 (Private Multi-AZ Web Tier)

- **Student name:** BUN Sengleang
- **Student ID:** e20220889
- **Learner Lab user name:** user5619592
- **Date completed:** 2026-12-03

> **Submission status: DRAFT — NOT YET PASSING.** The screenshots below are genuine captures from the lab session and are named according to the required checklist. Some captures show incomplete or failed acceptance tests. Do not claim the full practical is complete until the missing evidence is replaced with successful captures.

## 1. VPC & Subnets
![VPC and 4 subnets](images/01-vpc-subnets.png)

The subnet list shows four subnets in the custom VPC, but the visible names are `public-subnet-1`, `public-subnet-2`, `private-subnet-1`, and `private-subnet-2`, rather than the exact required names `pub-a`, `pub-b`, `priv-a`, and `priv-b`. CIDR/AZ details are not visible in this capture. **Needs a clearer final screenshot.**

## 2. Route Tables & NAT Gateway
![Private route table and NAT GW](images/02-route-tables-nat.png)

The private route table shows `0.0.0.0/0` routed to NAT gateway `nat-11e98a9683ef55b0b` and `10.20.0.0/16` routed locally. NAT status and public-subnet placement are not visible in this screenshot. **Needs a NAT Gateways page capture showing Available.**

## 3. Security Group Chaining
![Web-SG allowing ALB-SG only](images/03-security-groups.png)

The screenshot shows `Web-SG` inbound HTTP/TCP port 80 with source `ALB-SG`. This is the intended security-group chaining evidence.

## 4. Target Group Health
![Two healthy targets across AZs](images/04-alb-targets-healthy.png)

**Not passed at capture time:** `portal-tg` showed 0 healthy, 2 unhealthy, and 1 draining target. Replace this image after fixing the web instances and capturing both targets as Healthy.

## 5. Private EC2 Instances
![EC2 instances with no public IP](images/05-ec2-private-only.png)

The EC2 list shows Auto Scaling instances in `us-east-1a` and `us-east-1b`; the Public IPv4 DNS column is `-`. This screenshot does not show the private IPv4 addresses or subnet CIDRs, so the complete private-isolation check still needs a clearer capture.

## 6. Load Balancing Proof (Host #1 & Host #2)
![Browser host 1](images/06-browser-host1.png)

![Browser host 2](images/07-browser-host2.png)

**Not passed:** these are failure captures (connection timeout / 502 Bad Gateway), not successful web pages. The ALB DNS is `portal-alb-1807548059.us-east-1.elb.amazonaws.com`. Replace both with successful `http://` page captures showing BUN Sengleang, `e20220889`, and two different instance hostnames (one from each AZ).

## 7. Auto Scaling Self-Healing
![ASG replacement activity](images/08-asg-self-healing.png)

This is an EC2 instances-list capture showing one terminated instance and three running instances across two AZs. It is only indirect evidence of replacement; it does **not** show the Auto Scaling Activity history or prove the replacement registered Healthy. Replace with the ASG Activity and Details tabs showing the terminated instance, successful replacement launch, Desired/Min = 2, and health check type `EC2, ELB`.

## Clean-Up Confirmation

- [ ] `portal-asg`, `portal-lt`, `portal-alb`, `portal-tg`, `midterm-nat` (+ Elastic IP released), `Web-SG`, `ALB-SG`, `midterm-igw`, and `midterm-vpc` deleted.

> Keep resources running until all required evidence is captured and the lab instructions permit clean-up. Do not commit any `.pem` key files.

## Remaining work before final submission

1. Fix the unhealthy targets so `portal-tg` shows two Healthy targets.
2. Capture successful ALB responses from both AZs, with the student name, student ID, and distinct hostnames visible.
3. Capture the complete EC2 private IPv4/subnet details for both instances.
4. Capture the NAT Gateway status as Available and its public-subnet placement.
5. Capture Auto Scaling Activity history and Details showing the replacement event and `EC2, ELB` health checks.
6. Replace the draft screenshots above, then update the clean-up checklist after resources are deleted.
