# Cloud Lab 4 Submission — Amazon VPC

- **Student name:** BUN Sengleang
- **Student ID:** e20220889
- **Learner Lab user name:** `BUN_SENGLEANG`
- **Date completed:** 23 November 2026

---

## Part 1 — VPC and Internet Gateway

### VPC — `lab4-vpc`

![lab4-vpc](images/01-vpc.png)

VPC `vpc-0ad8aefa741e3ae82` (`lab4-vpc`) with IPv4 CIDR `10.0.0.0/24` in `us-east-1`.

### Internet gateway attached

![Internet gateway attached to lab4-vpc](images/02-internet-gateway.png)

---

## Part 2 — Public Subnet

### Public subnet — `lab4-public-subnet`

![lab4-public-subnet](images/03-public-subnet.png)

Subnet `subnet-003cbc6bed8a4e204` with CIDR `10.0.0.0/25` in `us-east-1a`.

### Public route table

![Public route table](images/04-public-route-table.png)

The public route table sends the default route (`0.0.0.0/0`) to the internet gateway.

### EC2 instance in the public subnet — `lab4-ec2-01`

![lab4-ec2-01 instance details](images/05-ec2-public.png)

| Field | Value |
| --- | --- |
| Instance ID | `i-0ba0d0013719c7b94` |
| Private IPv4 | `10.0.0.81` |
| Public IPv4 | `54.156.66.63` |
| Type / AZ | `t2.micro` / `us-east-1a` |

### Internet test from the public subnet

![Ping test from lab4-ec2-01](images/06-test-public.png)

From a Session Manager shell on `lab4-ec2-01`, I ran:

```bash
ping -c 4 google.com
```

Result:

```text
4 packets transmitted, 4 received, 0% packet loss, time 3005ms
```

---

## Part 3 — Private Subnet

### Private subnet — `lab4-private-subnet`

![lab4-private-subnet](images/07-private-subnet.png)

The private subnet (`10.0.0.128/25`) is associated with the private route table.

### NAT gateway — `lab4-nat-gateway`

![lab4-nat-gateway](images/08-nat-gateway.png)

| Field | Value |
| --- | --- |
| NAT gateway ID | `nat-009e361c1f8eda640` |
| Connectivity type | Public |
| State | Available |
| Subnet | `lab4-public-subnet` |
| Public / private IPv4 | `3.220.192.223` / `10.0.0.93` |

### Private route table

![Private route table](images/09-private-route-table.png)

The private route table sends the default route (`0.0.0.0/0`) to the NAT gateway.

### EC2 instance in the private subnet — `lab4-private-ec2`

![lab4-private-ec2 instance details](images/10-ec2-private.png)

| Field | Value |
| --- | --- |
| Instance ID | `i-01e056cda2c3cb183` |
| Private IPv4 | `10.0.0.194` |
| Public IPv4 | none |
| Subnet | `lab4-private-subnet` |
| IAM role | `LabRole` |

### Internet test from the private subnet

![Run Command output on lab4-private-ec2](images/11-test-private.png)

I used Systems Manager **Run Command** (`AWS-RunShellScript`) on `lab4-private-ec2` to request `https://aws.amazon.com`. The command finished with status **Success** and returned:

```text
HTTP/2 200
content-type: text/html;charset=utf-8
```

The private instance reached the internet through the NAT gateway.

---

## Questions

### 1. The VPC is `10.0.0.0/24` and the subnets are `10.0.0.0/25` and `10.0.0.128/25`. How many IP addresses does each block contain, and why do the two subnets not overlap?

- `10.0.0.0/24` contains **256** addresses (`2^(32-24)`).
- Each `/25` contains **128** addresses (`2^(32-25)`).

The first subnet covers `10.0.0.0`–`10.0.0.127` and the second covers `10.0.0.128`–`10.0.0.255`. The two ranges split the `/24` exactly in half and share no addresses, so they do not overlap. AWS reserves 5 addresses in each subnet, leaving **123 usable** addresses per subnet.

### 2. Both subnets are in the same VPC. What exactly makes `lab4-public-subnet` public and `lab4-private-subnet` private?

The **route table** associated with each subnet decides this:

- `lab4-public-subnet` → route table with `0.0.0.0/0` → **Internet Gateway**.
- `lab4-private-subnet` → route table with `0.0.0.0/0` → **NAT Gateway**.

A subnet is public only if its route table has a direct route to an internet gateway. Being in the same VPC does not make both subnets public.

### 3. Why is the NAT gateway placed in the public subnet and not in the private one?

A public NAT gateway has to send traffic out to the internet itself, so it needs a route to the internet gateway. Only the public subnet has that route. Instances in the private subnet send outbound traffic to the NAT gateway, which forwards it through the internet gateway using its own public IP (`3.220.192.223`). If the NAT gateway were in the private subnet, its default route would point back to itself and traffic could never reach the internet.

### 4. `lab4-ec2-02` has no public IP address. Can someone on the internet open a connection to it? Can it download updates? Explain both answers.

*(In my lab this instance is named `lab4-private-ec2`.)*

- **Inbound from the internet — No.** The instance has no public IP address, so there is no internet address to reach it at. The NAT gateway only allows return traffic for connections that the instance itself started. It does not accept new inbound connections.
- **Downloading updates — Yes.** The instance can start outbound connections. They go to the NAT gateway and then through the internet gateway. The response (for example, a package download) comes back the same way. The Run Command test returning `HTTP/2 200` from `https://aws.amazon.com` confirms this.

### 5. You tested internet access with Systems Manager instead of SSH. Why did the instances need `LabInstanceProfile` for this?

The instance profile attaches an IAM role (`LabRole`) to the instance. The SSM Agent running on the instance uses that role's temporary credentials to register with Systems Manager and talk to the service. The role needs permissions like those in `AmazonSSMManagedInstanceCore`. Without the role, the instance cannot register, so Session Manager and Run Command cannot reach it. With the role, I could manage both instances without SSH keys, open port 22, or (for the private instance) a public IP.

---

## Problems and how I solved them (optional)

- **Private instance showed "Not connected" in Session Manager:** I checked that the instance had the `LabRole` IAM role and that the private route table sent `0.0.0.0/0` to the NAT gateway. After the instance registered with Systems Manager, I ran the internet test with **Run Command**, which completed successfully.

## AI note (optional)

I used an AI assistant to help organize the evidence and explain the VPC, route table, NAT gateway, and Systems Manager concepts. I checked the results against the AWS console screenshots and the successful connectivity tests (0% packet loss from the public instance, `HTTP/2 200` from the private instance).

## Clean up

- [x] Instances `lab4-ec2-01` and `lab4-private-ec2` terminated.
- [x] NAT gateway `lab4-nat-gateway` deleted and its Elastic IP released.
- [x] Internet gateway detached and deleted.
- [x] `lab4-vpc` deleted.
