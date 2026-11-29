# Cloud Lab 2 Submission — Load Balancer and Auto Scaling

- **Student name:** BUN Sengleang
- **Student ID:** e20220889
- **Learner Lab user name:** `BUN_SENGLEANG`
- **Date completed:** 1 November 2026

---

## Security groups

### LoadBalancerSecurityGroup

![LoadBalancerSecurityGroup](images/01-sg-load-balancer.png)

### LaunchTemplateSecurityGroup

![LaunchTemplateSecurityGroup](images/02-sg-launch-template.png)

---

## Target group

### LoadBalancerTargetGroup

![LoadBalancerTargetGroup](images/03-target-group.png)

Both registered targets are healthy.

### Health checks

![Health checks](images/04-health-checks.png)

Health check settings: HTTP on the traffic port, path `/`, success code 200, interval 30 seconds, timeout 5 seconds, healthy threshold 5, unhealthy threshold 2.

---

## Application Load Balancer

### Load balancer list

![Load balancer list](images/05-load-balancer-list.png)

### Load balancer details

![Load balancer details](images/06-load-balancer-details.png)

---

## Launch template

### AutoScalingLaunchTemplate

![AutoScalingLaunchTemplate](images/07-launch-template.png)

---

## Auto Scaling group

### Auto Scaling groups

![Auto Scaling groups](images/08-asg-list.png)

`MyAutoScalingGroup` is at desired capacity with 2/2 instances healthy.

### Auto Scaling group details

![Auto Scaling group details](images/09-asg-details.png)

Review page for `MyAutoScalingGroup`: launch template `AutoScalingLaunchTemplate`, load balancer `MyLoadBalancer` with target group `LoadBalancerTargetGroup`, health check type EC2 and ELB, desired 2, minimum 2, maximum 3.

---

## Load balancing test

### First request

![First request](images/10-browser-1.png)

### Second request, different host

![Second request, different host](images/11-browser-2.png)

---

## Simulated application failure

### Stopping httpd

![Stopping httpd](images/12-stop-httpd.png)

### Target unhealthy or draining

![Target unhealthy or draining](images/13-target-unhealthy.png)

### New target healthy

![New target healthy](images/14-target-replaced.png)

After the failure test, the Auto Scaling group replaced the unhealthy instance. The target group showed two healthy targets while the failed instance was being drained and removed.

**About how many minutes passed between stopping httpd and the new instance becoming healthy?**

Approximately 5 minutes.

---

## Questions

1. **Why does the page show a different host name when you refresh it?**

   The Application Load Balancer distributes incoming requests among multiple healthy EC2 instances. Each instance has its own hostname, so refreshing the page may show a different hostname.

2. **After you stopped httpd, the instance was still running in EC2, but the target group marked it unhealthy. What did the health check test, and why did the instance fail it?**

   The health check tested whether the web application responded successfully to an HTTP request on the configured path `/`. After I stopped `httpd`, the web server could no longer respond successfully, so the target was marked unhealthy.

3. **Who replaced the failed instance: the load balancer, the target group, or the Auto Scaling group? Explain the role of each one.**

   The **Auto Scaling group** replaced the failed instance. The **load balancer** distributes incoming requests, the **target group** checks the health of registered instances, and the **Auto Scaling group** maintains the desired number of instances by replacing unhealthy ones.

4. **With desired 2, minimum 2 and maximum 3, how many instances run normally? In what situation could there be 3?**

   Normally, the group maintains 2 instances. It can have 3 instances if a scaling policy or another scaling action increases the desired capacity, up to the maximum of 3.

5. **The instances' security group allows HTTP from anywhere. How could you change it so that the instances accept HTTP only from the load balancer?**

   Change the inbound HTTP rule in `LaunchTemplateSecurityGroup` so that its source is `LoadBalancerSecurityGroup` instead of `0.0.0.0/0`. This allows HTTP traffic from the load balancer while restricting direct HTTP access from other sources.

---

## Problems and how I solved them (optional)

**Load balancer timed out.** At first, requests to the load balancer's DNS name timed out:

![Load balancer timeout 1](images/problem-timeout-1.png)

![Load balancer timeout 2](images/problem-timeout-2.png)

![Load balancer timeout 3](images/problem-timeout-3.png)

`LoadBalancerSecurityGroup` allowed HTTP from `0.0.0.0/0`, but it was not attached to `MyLoadBalancer`. I edited the load balancer's security groups and selected `LoadBalancerSecurityGroup`:

![LoadBalancerSecurityGroup attached to MyLoadBalancer](images/problem-sg-attached.png)

After that, `curl` returned `HTTP/1.1 200 OK`:

![curl request succeeds](images/problem-curl-success.png)

**Targets unhealthy or draining during the failure test.** During the failure test, the target group initially showed targets in states such as Unhealthy or Draining. I refreshed the target group and waited for the Auto Scaling group to terminate the unhealthy instance and launch a replacement. After the health checks passed, the replacement instance became healthy.

---

## AI note (optional)

I used ChatGPT to help explain the AWS services, guide the lab steps, review the screenshot naming, and prepare answers to the lab questions. I checked the guidance against the lab instructions and the AWS console results.

---

## Clean up

- [x] `MyAutoScalingGroup` deleted and its instances terminated.
- [x] `AutoScalingLaunchTemplate` deleted.
- [x] `MyLoadBalancer` and `LoadBalancerTargetGroup` deleted.
- [x] Both security groups deleted.
