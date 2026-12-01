# End-to-End DevOps CI/CD Pipeline for a Java Application

A Spring Boot app delivered through Jenkins, Maven, SonarQube, Docker, Kubernetes (k3s) and Prometheus, on an AWS EC2 server provisioned by Terraform and configured by Ansible.

## Architecture

```
Developer -> git push -> GitHub -> Jenkins
  -> Maven build + tests -> SonarQube + quality gate
  -> Docker build -> push to Docker Hub
  -> deploy.sh -> Kubernetes (k3s) Deployment + Service
  -> Prometheus scrapes /actuator/prometheus + node metrics

Terraform -> EC2 + security group (run once)
Ansible   -> Java, Docker, Jenkins, SonarQube, k3s, Helm (run once)
```

## URLs (after setup)

- Jenkins: `http://<EC2_IP>:8080`
- SonarQube: `http://<EC2_IP>:9000`
- App: `http://<EC2_IP>/`
- Prometheus: `http://<EC2_IP>:30090`

## Clean up

```bash
cd terraform && terraform destroy
```
