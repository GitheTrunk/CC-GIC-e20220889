# Cloud Lab 9 Submission — Amazon ECS

This README documents the Amazon ECS deployment for Cloud Lab 9. Keep it in `lab9/`, with the six screenshots in `lab9/images/` and the application files in `lab9/app/`. Replace the student details below with your information.

| Item | Details |
|---|---|
| Student name | BUN Sengleang |
| Student ID | e20220889 |
| Learner Lab user name | BUN_SENGLEANG |
| Region | US East (N. Virginia) — `us-east-1` |

---

## 1. Image in ECR

![ECR repository with the latest image](images/01-ecr-image.png)

## 2. Target group health

![Two healthy targets](images/02-target-health.png)

## 3. ECS service

![ecs-demo-service with 2 running tasks](images/03-ecs-service.png)

## 4. Load balancer

![ecs-demo-alb details](images/04-load-balancer.png)

## 5–6. Application in two Availability Zones

![Zone us-east-1a](images/05-app-zone-a.png)

![Zone us-east-1b](images/06-app-zone-b.png)

## Application files

- [app/app.py](app/app.py)
- [app/Dockerfile](app/Dockerfile)

---

## Questions

### 1. Put these in the order they happen and say what each does: `docker push`, `docker build`, `docker login`, `docker tag`.

The correct order is:

1. `docker build` — builds the container image from the Dockerfile.
2. `docker login` — authenticates Docker to the Amazon ECR registry.
3. `docker tag` — gives the local image the ECR repository address and tag.
4. `docker push` — uploads the tagged image to the ECR repository.

### 2. What is the difference between the ECR repository, the ECS task definition, a task and the ECS service?

- **ECR repository:** Stores container images that ECS can download and run.
- **Task definition:** A blueprint describing how to run the application, including its image, CPU, memory, ports and roles.
- **Task:** A running instance of a task definition. In this lab, each Fargate task runs the Flask container.
- **ECS service:** Maintains the desired number of running tasks and connects them to the load balancer. This lab service is configured to run two tasks.

### 3. `ecs-task-sg` allows port 5000 only from `alb-sg`. What would happen if you opened `http://<task-public-IP>:5000` directly in your browser? Why is this rule safer than allowing port 5000 from anywhere?

The direct request should be blocked because the task security group accepts inbound traffic on port 5000 only when it comes from the security group attached to the Application Load Balancer. Allowing traffic only from `alb-sg` prevents arbitrary internet clients from directly reaching the application container. Users access the application through the ALB instead.

### 4. Why must the target group use the target type IP addresses for Fargate tasks?

Fargate tasks use their own elastic network interfaces and are registered in the target group by their private IP addresses. Therefore, the target group must use the **IP addresses** target type rather than the EC2 instance target type.

### 5. Stop one of the two tasks in the console (optional). What does the service do, and why?

If one task is stopped manually, the ECS service detects that the number of running tasks is below the desired count of two and starts a replacement task. This helps maintain the configured capacity and availability of the application.

---

## Problems and how I solved them

- **Cloud9 environment creation was denied:** The Learner Lab permissions did not allow `cloud9:CreateEnvironmentEC2`. I used an Amazon Linux 2023 EC2 instance as the build environment instead, installed Docker, and built and pushed the image to ECR.
- **Browser could not initially reach the load balancer DNS:** I verified the deployment with `curl` from the EC2 build instance. The ALB returned HTTP 200 and the application page. I later opened the HTTP ALB DNS address successfully in the browser and confirmed responses from both Availability Zones.

## AI note

An AI assistant helped troubleshoot the Cloud9 permission limitation and browser connectivity. I checked the deployment by confirming that the ECS service had two running tasks, both target group targets were healthy, and the ALB returned the application page with an Availability Zone value.

## Clean up

Complete these items after capturing all required evidence and when you no longer need the deployment:

- [ ] ECS service and cluster deleted.
- [ ] Load balancer and target group deleted.
- [ ] Cloud9 environment (or EC2 build instance) deleted.
- [ ] ECR repository deleted.
- [ ] Security groups `ecs-task-sg` and `alb-sg` deleted.
