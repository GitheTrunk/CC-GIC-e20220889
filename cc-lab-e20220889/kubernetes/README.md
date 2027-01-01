# Submission — Kubernetes and Amazon EKS

- **Student name:** BUN SENGLEANG
- **Student ID:** e20220889
- **Learner Lab user name:** voclabs/user5619592=BUN_SENGLEANG
- **Date completed:** TODO

## Part 1 — Kubernetes on my computer

### 1. Local cluster

![Local cluster](images/01-local-cluster.png)

TODO

### 2. Version 1 in the browser

![Version 1](images/02-local-v1.png)

TODO

### 3. Self-healing

![Self-healing](images/03-self-healing.png)

TODO

### 4. Version 2 in the browser

![Version 2](images/04-local-v2.png)

TODO

## Part 2 — Amazon EKS

### 5. EKS cluster

![EKS cluster](images/05-eks-cluster.png)

The cluster `tickets-eks` has the status Active and runs Kubernetes 1.37.

### 6. Image in ECR

![Image in ECR](images/06-ecr-image.png)

The repository `tickets-web` holds the image with the tag `v2`. "Last pulled at" shows that the nodes downloaded it.

### 7. Nodes

![Nodes](images/07-eks-nodes.png)

The node group `tickets-nodes` has two t3.medium nodes, and both are Ready.

### 8. Application on AWS

- **Web address:** http://a9ebcf6060bd64e30a4632c142892b0b-487833596.us-east-1.elb.amazonaws.com:8080
- **Tested by:** TODO (team number and tests passed)

![Load balancer](images/08-load-balancer.png)

The DNS name of the load balancer is the same as in the web address. It listens on port 8080.

### 9. High availability

![Node drain](images/09-node-drain.png)

Before the drain, two pods ran on `ip-172-31-12-150` and one on `ip-172-31-24-114`. After I drained `ip-172-31-12-150`, all three pods ran on `ip-172-31-24-114`, and the page kept answering.

## Files

- [app/default.conf.template](app/default.conf.template)
- [app/Dockerfile](app/Dockerfile)
- [k8s/deployment.yaml](k8s/deployment.yaml)
- [k8s/service.yaml](k8s/service.yaml)

## Questions

1. **You deleted a pod and a new one appeared. Which Kubernetes object made that happen, and how did it know that a pod was missing?**

   TODO

2. **You scaled to five pods, but after you applied version 2 there were three. Why? What should you change to keep five?**

   TODO

3. **The site kept answering during the update to version 2. Explain the part of the `readinessProbe` in this.**

   TODO

4. **`service.yaml` is the same file in both parts. What did it create on your computer, and what did it create on AWS?**

   TODO

5. **Compare EKS with the ECS service on Fargate from Lab 9. Name one thing you had to manage in this lab that Fargate managed for you, and one advantage of using Kubernetes.**

   TODO

## Problems and how I solved them (optional)

- **The cluster could not be created:** `Subnets specified must be in at least two different AZs`. The default VPC had only one subnet, in us-east-1a. I created the missing default subnet in us-east-1b with `aws ec2 create-default-subnet`, and the cluster was then accepted.
- **`ExpiredToken` errors:** I ran AWS commands in the terminal on my Mac, where the AWS login had expired. In CloudShell, which uses the console login, they worked.

## AI note (optional)

I used Claude (AI) for the commands and for finding errors in this lab, and to prepare this report file. One suggestion was to create the missing subnet in us-east-1b. I checked it by listing the subnets again: there were two, and the cluster status changed to `CREATING`.

## Clean up

- [ ] Application deleted with `kubectl delete -f k8s/`, and the load balancer is gone.
- [ ] Node group `tickets-nodes` deleted, then cluster `tickets-eks` deleted.
- [ ] ECR repository `tickets-web` deleted.
- [ ] No EC2 instance is running.
- [ ] Local application deleted and the Docker Desktop cluster stopped.
