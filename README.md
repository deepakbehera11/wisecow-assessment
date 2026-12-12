# AccuKnox - Wisecow Practical Assessment

This repository contains the complete containerization, Kubernetes deployment, automated CI/CD pipeline, TLS termination setup, and application monitoring scripts for the **Wisecow** application.

---

## Architecture Overview

![Wisecow Architecture & CI/CD Pipeline](screenshots/architecture.jpg)



## Problem Statement 1- Containerisation and Deployment of Wisecow Application on Kubernetes 

#### Objective: To containerize and deploy the Wisecow application, hosted in the  GitHub repository, on a Kubernetes environment with secure TLS communication.

### ~ Dockerization
* Docker & Minikube (running on WSL2)

* `kubectl` configured for  Minikube cluster

* Created a Dockerfile and packaged wisecow.sh and its dependencies into a docker image tested it locally and pushed it to Docker Hub:

```bash
docker build -t wisecow:v1 .

docker run -d --name wisecow -p 4499:4499 wisecow:v1

docker push deepak171/wisecow:v1
```

![alt text](screenshots/docker-images.png)

![alt text](screenshots/docker_ps.png)

![alt text](screenshots/dockerHub.png)


### ~ Kubernetes Deployment
* Defined Kubernetes yaml manifest files for deploying the Wisecow application in a Kubernetes environment on minikube.

* Created service file to expose the wisecow application as a Kubernetes service for accessibility.



```bash
kubectl apply -f deployment.yaml

kubectl apply -f service.yaml

kubectl port-forward service/wisecow-service 8080:4499  
```
### ~ Automated CI/CD Pipeline (GitHub Actions)
Configured `.github/workflows/ci-cd.yaml` with repository secrets (`DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`, and `KUBECONFIG_DATA`):
* **Build & Push:** Builds the Docker image on push to `main`, tags it with `github.sha`, and pushes it to Docker Hub. Automating the build and push of the Docker image to a 
container registry whenever changes are committed to the 
repository.

* **GitHub secrets:** The workflow use these secrets:
* DOCKERHUB_USERNAME – Docker Hub username.

* DOCKERHUB_TOKEN – Docker Hub access token with Read & Write permissions. 

* **Deploy:** Updates the image tag in `k8s/deployment.yaml`, applies and automatically 
deploy the updated application to the Kubernetes environment following successful image builds. The planned deployment stage uses a self-hosted GitHub Actions runner on the local machine to access Minikube. 

![alt text](screenshots/github_actions.png)

### ~ TLS Setup
* Enabling ingress addons and installing certificate 
* Creating cerificate.yaml to create the ClusterIssuer and Certificate manifest
* creating ingress.yaml to create the HTTPS Ingress rule routing from wisecow.local to the wisecow.service
* Then running `minikube tunnel` in a second terminal connecting the local ports 80 and 443 straight into the Minikube Ingress controller. 

```bash
minikube addons enable ingress    #Enabling NGINX INGRESS
minikube addons list        #look for ingress to conform it enabled

kubectl apply -f https://github.com/cert-manager/cert-manager/releases/latest/download/cert-manager.yaml     # Install Cert manager

kubectl get pods -n cert-manager   # conform all three pods are running

kubectl apply -f k8s/certificate.yaml
kubectl apply -f k8s/ingress.yaml               
```

![alt text](screenshots/k8s.png)
![alt text](screenshots/kubectl_tls.png)
![alt text](screenshots/k8s_ingress.png)
![alt text](screenshots/Minikube_tunnel.png)


### 4. Expose Locally & Verify HTTPS
1. Start the Minikube tunnel in a dedicated terminal window:
   ```bash
   minikube tunnel
   ```
2. Map `wisecow.local` to `127.0.0.1` in `/etc/hosts` (and your Windows `hosts` file if testing via a Windows browser):
   ```bash
   echo "127.0.0.1 wisecow.local" | sudo tee -a /etc/hosts
   ```
3. Verify the TLS handshake and application output:
   ```bash
   curl -vk https://wisecow.local
   ```

![alt text](screenshots/k8s_endpoint.png)

![alt text](screenshots/GithubActions_build-push.png)
![alt text](screenshots/GithubActions_deploy.png)

---

## Problem Statement 2: Monitoring & Health Check Scripts

### 1. System Health Monitoring Script (`scripts/system_health.sh`)
Monitors **CPU usage, memory usage, disk space, and running process count** against predefined thresholds (`80%` CPU, `80%` Memory, `85%` Disk, `500` Processes) and logs alerts to both the console and `system_health.log`.

```bash
chmod +x scripts/system_health.sh
./scripts/system_health.sh
```

![alt text](screenshots/system_health.png)


### 2. Application Health Checker (`scripts/app_health.sh`)
Sends an HTTP request to the Wisecow endpoint, inspects the HTTP status code, and reports whether the application is **UP** (`HTTP 200`) or **DOWN**.

```bash
chmod +x scripts/app_health.sh
./scripts/app_health.sh
```
![alt text](screenshots/app_health.png)



---

