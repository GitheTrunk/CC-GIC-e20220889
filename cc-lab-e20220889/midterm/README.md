# Midterm Practical Exam — Variant 1 (Private Multi-AZ Web Tier)

- **Student name:** BUN Sengleang
- **Student ID:** e20220889
- **Learner Lab user name:** voclabs/user5619592=BUN_SENGLEANG
- **Date completed (deployment and tests):** December 3, 2026

**Submission status:** All eight screenshot slots contain original captures from the rebuild. Screenshots 03, 04, 06, and 07 meet the checklist. Screenshots 01, 02, 05, and 08 show partial evidence and need the final views described below. Cleanup confirmation is pending.

## 1. VPC & Subnets

The lab uses `midterm-vpc` (`10.20.0.0/16`) in N. Virginia. The public route table `pub-rt` sends `0.0.0.0/0` to the internet gateway.

| Availability Zone | Public subnet | Private subnet |
|---|---|---|
| us-east-1a | `pub-a` · `10.20.1.0/24` | `priv-a` · `10.20.11.0/24` |
| us-east-1b | `pub-b` · `10.20.2.0/24` | `priv-b` · `10.20.12.0/24` |

![Four available subnets in the midterm VPC](images/01-vpc-subnets.png)

**Final capture needed.** The saved table shows the names and CIDRs. The Availability Zone column and public route are in separate views. Show the Subnets table filtered to `midterm-vpc`, including names, CIDRs, and zones, beside the Routes tab for `pub-rt`.

## 2. Route Tables & NAT Gateway

Both private subnets are associated with `priv-rt`. Its active routes are `10.20.0.0/16 → local` and `0.0.0.0/0 → nat-00ec36edc33b49e0c`.

![Private default route to the NAT gateway and the local VPC route](images/02-route-tables-nat.png)

**Final capture needed.** The routes are visible. A NAT gateway details view is still needed to verify its state and subnet. Show these routes beside the NAT gateway details, with `midterm-nat`, its **Available** state, and its public subnet visible.

## 3. Security Group Chaining

`ALB-SG` accepts inbound HTTP on TCP port 80 from `0.0.0.0/0`. The sole inbound rule on `Web-SG` permits TCP port 80 from `ALB-SG` (`sg-0ed6958b7aa923d47`).

![Web-SG inbound rule allowing HTTP from ALB-SG](images/03-security-groups.png)

## 4. Target Group Health

`portal-alb` forwards HTTP traffic to `portal-tg`. Both original targets passed their health checks on port 80, one in each Availability Zone.

![Two healthy targets across us-east-1a and us-east-1b](images/04-alb-targets-healthy.png)

## 5. Private EC2 Instances

The original two running instances in `portal-asg` had no public IPv4 address. Their private IPv4 addresses were `10.20.11.48` in `priv-a` and `10.20.12.5` in `priv-b`.

![Both instances running without public IPv4 and private details for the selected instance](images/05-ec2-private-only.png)

**Final capture needed.** Each instance’s private address was recorded in a separate capture. Show both running instances in one EC2 Instances table with their private IPv4 addresses and empty public IPv4 fields. If capturing after the replacement test, use the current instance pair.

## 6. Load Balancing Proof (Host #1 & Host #2)

Both browser requests used `http://portal-alb-85346003.us-east-1.elb.amazonaws.com/`. The page displayed the same student name and ID with a different server hostname.

**Host 1** — `ip-10-20-12-5.ec2.internal` in `us-east-1b`.

![Student portal served by the host in us-east-1b](images/06-browser-host1.png)

**Host 2** — `ip-10-20-11-48.ec2.internal` in `us-east-1a`.

![Student portal served by the host in us-east-1a](images/07-browser-host2.png)

## 7. Auto Scaling Self-Healing

`portal-asg` used launch template `portal-lt` with desired and minimum capacity 2, maximum capacity 3, and EC2 and ELB health checks. After instance `i-0b210296337c23fd3` was taken out of service, Auto Scaling successfully launched `i-00c02faf6351d5da7`. The replacement became **Healthy** in `portal-tg` in `us-east-1a` alongside the surviving target in `us-east-1b`.

![Auto Scaling activity showing termination in progress and a successful replacement launch](images/08-asg-self-healing.png)

**Final capture needed.** The activity records the replacement launch and the old instance draining. The health check types were captured separately during group creation. Show the termination and successful replacement launch in the group's Activity history beside the Details tab showing health check type **EC2, ELB**.

## Clean-Up Confirmation

- [x] `portal-asg` and its instances, `portal-lt`, `portal-alb`, `portal-tg`, `midterm-nat`, `Web-SG`, `ALB-SG`, `midterm-igw`, and `midterm-vpc` deleted, and the NAT gateway's Elastic IP released.
