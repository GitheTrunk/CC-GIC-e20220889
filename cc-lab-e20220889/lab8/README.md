# Cloud Lab 8 — Getting Started with Cost Estimation

| Student detail | Value |
|---|---|
| Name | BUN Sengleang |
| Student ID | e20220889 |
| Public estimate | [Open the AWS Pricing Calculator estimate](https://calculator.aws/#/estimate?id=b04519aa9086faa2989fa360404057af6f298421) |

## Objective

Build a cost estimate for a three-tier web application in AWS Pricing Calculator, export it as a CSV file, and share the estimate with a public link.

## Configured services

All services are configured in **US West (Oregon)**.

### Elastic Load Balancing — Application Load Balancer

- Description: `LoadBalancer`
- Application Load Balancers: 1
- Processed bytes for EC2 targets: 0.36 GB/hour
- New connections: 100/second
- Average connection duration: 3 minutes
- Requests: 400/second
- Rule evaluations per request: 20
- Processed bytes for Lambda targets: skipped

### Amazon EC2

- Description: `EC2`; operating system: Linux
- Workload: Daily spike traffic, Monday–Friday; baseline 1 instance, peak 2 instances, default peak duration
- Instance: `t4g.small`; On-Demand pricing
- EBS: gp3, 30 GB; default IOPS and throughput
- Data transfer: inbound from Internet, 50 GB/month; outbound to Internet, 200 GB/month

### Amazon RDS for MySQL

- Description: `Database`; quantity: 1
- Instance: `db.m6g.large`; Multi-AZ deployment; default pricing model
- Storage: gp2, 100 GB
- RDS Proxy, Backup Storage, and Snapshot Export: skipped

## Estimate results

| Service | Monthly cost | First 12 months |
|---|---:|---:|
| Application Load Balancer | $51.47 | $617.64 |
| Amazon EC2 | $32.19 | $386.31 |
| Amazon RDS for MySQL | $244.92 | $2,939.04 |
| **Total** | **$328.58** | **$3,942.96** |

Upfront cost: **$0.00 USD**. The exported values are in [`estimate.csv`](estimate.csv). AWS Pricing Calculator provides estimates; actual charges can vary with usage and applicable taxes.

## Screenshots

### 01 — Services added

![My Estimate with Elastic Load Balancing, EC2, and RDS for MySQL](images/01-services-added.png)

### 02 — Load balancer configuration

![Application Load Balancer and LCU configuration](images/02-load-balancer.png)

### 03 — EC2 configuration

![EC2 instance, workload, pricing, and storage configuration](images/03-ec2.png)

### 04 — Estimate summary

![Estimate summary with total and service costs](images/04-summary.png)

### 05 — CSV export

![Exported AWS Pricing Calculator estimate](images/05-csv-export.png)

### 06 — Share link

![AWS Pricing Calculator share link](images/06-share-link.png)

### Remaining required evidence

The `05-csv-export.png` screenshot shows the downloaded estimate, but it does not show the Export → CSV confirmation dialog requested by the lab instructions. Recapture it with the confirmation dialog and downloaded CSV visible if you need to meet that screenshot requirement exactly.

## Submission files

- `README.md` — this report, including the public estimate link
- `estimate.csv` — exported cost estimate
- `images/` — screenshots listed above
