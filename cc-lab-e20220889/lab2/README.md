# Cloud Lab 2 Submission — Load Balancer and Auto Scaling

- **Student name:** BUN Sengleang
- **Student ID:** e20220889
- **Learner Lab user name:** `BUN_SENGLEANG`
- **Date completed:** 1 November 2026

---

## Security groups

### LoadBalancerSecurityGroup

![LoadBalancerSecurityGroup](images/07-load-balancer-security-group.png)

It allows inbound HTTP (TCP 80) from `0.0.0.0/0`. After the load balancer timed out (see [Problems](#problems-and-how-i-solved-them-optional)), I attached this security group to `MyLoadBalancer`:

![LoadBalancerSecurityGroup attached to MyLoadBalancer](images/09-load-balancer-security-group-updated.png)

### LaunchTemplateSecurityGroup

![LaunchTemplateSecurityGroup](images/05-launch-template-security-group.png)

---

## Target group

### LoadBalancerTargetGroup

![LoadBalancerTargetGroup](images/02-target-group.png)

`LoadBalancerTargetGroup` uses target type **Instance**, protocol **HTTP: 80**, and is attached to `MyLoadBalancer`. Both registered targets are **Healthy**.

### Health checks

_Screenshot not captured._ The health check used the target group's HTTP settings on port 80 with path `/`.

---

## Application Load Balancer

### Load balancer list

![Load balancer list](images/06-load-balancer.png)

### Load balancer details

![Load balancer details](images/04-load-balancer-details.png)

---

## Launch template

### AutoScalingLaunchTemplate

_Screenshot not captured._ The launch template used `LaunchTemplateSecurityGroup` (shown above).

---

## Auto Scaling group

### Auto Scaling groups

_Screenshot not captured._

### Auto Scaling group details

_Screenshot not captured._ `MyAutoScalingGroup` was configured with desired capacity 2, minimum 2 and maximum 3, attached to `LoadBalancerTargetGroup`.

---

## Load balancing test

### First request

![First request](images/11-browser-response-instance-1.png)

### Second request, different host

![Second request, different host](images/12-browser-response-instance-2.png)

The same load balancer address returned pages from two different EC2 host names. I also checked it with `curl`, which returned `HTTP/1.1 200 OK`:

![curl request succeeds](images/10-curl-success.png)

---

## Simulated application failure

### Stopping httpd

![Stopping httpd](images/13-instance-connect-stop-httpd.png)

### Target unhealthy or draining

![Target unhealthy or draining](images/14-target-group-health-status.png)

The target group shows 3 targets: 1 healthy, 1 unhealthy and 1 draining.

### New target healthy

_Screenshot not captured._

**About how many minutes passed between stopping httpd and the new instance becoming healthy?**

<!-- TODO: fill in the approximate number of minutes -->
About ___ minutes.

---

## Questions

1. **Why does the page show a different host name when you refresh it?**

   The Application Load Balancer distributes requests across the healthy instances in its target group. Each instance serves a page containing its own host name, so when a refresh is routed to a different instance, a different host name appears.

2. **After you stopped httpd, the instance was still running in EC2, but the target group marked it unhealthy. What did the health check test, and why did the instance fail it?**

   The health check sends an HTTP request to the instance on port 80 at the path `/` and expects a successful response (HTTP 200). EC2 only checks that the virtual machine is running. After `httpd` was stopped, nothing was listening on port 80, so the request failed and the target group marked the instance unhealthy even though the instance itself was still running.

3. **Who replaced the failed instance: the load balancer, the target group, or the Auto Scaling group? Explain the role of each one.**

   The **Auto Scaling group** replaced it.
   - **Load balancer:** receives client requests and forwards them only to healthy targets.
   - **Target group:** holds the list of registered instances and runs health checks on them to decide which are healthy.
   - **Auto Scaling group:** keeps the desired number of instances running. Because it uses the load balancer's (ELB) health checks, it saw the instance as unhealthy, terminated it and launched a new one from the launch template, which was then registered in the target group.

4. **With desired 2, minimum 2 and maximum 3, how many instances run normally? In what situation could there be 3?**

   Normally **2** instances run (the desired capacity). There could be **3** for a short time while the Auto Scaling group launches a replacement before the unhealthy instance has finished draining and terminating, or if a scaling policy raised the desired capacity because of higher load. It can never go above the maximum of 3.

5. **The instances' security group allows HTTP from anywhere. How could you change it so that the instances accept HTTP only from the load balancer?**

   Edit the inbound HTTP (port 80) rule in `LaunchTemplateSecurityGroup` and change its source from `0.0.0.0/0` to the security group `LoadBalancerSecurityGroup`. The load balancer's security group still allows HTTP from anywhere, but the instances then accept HTTP only from the load balancer.

---

## Problems and how I solved them (optional)

At first, requests to the load balancer's DNS name timed out:

![Load balancer timeout 1](images/01-load-balancer-timeout-1.png)

![Load balancer timeout 2](images/03-load-balancer-timeout-2.png)

![Load balancer timeout 3](images/08-load-balancer-timeout-3.png)

`LoadBalancerSecurityGroup` already allowed HTTP (port 80) from anywhere, but it was not the security group attached to `MyLoadBalancer`, so HTTP requests could not reach it. I edited the load balancer's security groups on the **Security** tab and selected `LoadBalancerSecurityGroup` (see the screenshot above). After that, `curl` returned `HTTP/1.1 200 OK` and the browser reached both instances.

---

## Clean up

- [x] `MyAutoScalingGroup` deleted and its instances terminated.
- [x] `AutoScalingLaunchTemplate` deleted.
- [x] `MyLoadBalancer` and `LoadBalancerTargetGroup` deleted.
- [x] Both security groups deleted.
