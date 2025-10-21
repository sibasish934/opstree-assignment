# Opstree DevOps Interview Assignment

A comprehensive Kubernetes deployment with monitoring and logging infrastructure using Terraform, Prometheus, Grafana, and EFK stack.

## 📋 Table of Contents
- [Overview](#overview)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Terraform Infrastructure](#terraform-infrastructure)
- [Application Deployment](#application-deployment)
- [Monitoring Setup](#monitoring-setup)
- [Logging Setup](#logging-setup)
- [Verification](#verification)

## 🎯 Overview

This project demonstrates a production-ready Kubernetes deployment featuring:
- Infrastructure as Code using Terraform
- Application deployment with ConfigMaps and environment variables
- Horizontal Pod Autoscaling (HPA)
- Monitoring with Prometheus and Grafana
- Centralized logging with EFK (Elasticsearch, Fluent Bit, Kibana)

## 🏗️ Architecture

The infrastructure consists of three main namespaces:
- **app**: Application workloads
- **monitoring**: Prometheus and Grafana stack
- **logging**: EFK stack for log aggregation

## 📦 Prerequisites

- AWS EKS cluster
- kubectl configured
- Terraform installed
- Helm 3.x
- eksctl

## 🚀 Terraform Infrastructure

### Validation

![Terraform Validate](./images/terraform-validate.png)

### Planning

```bash
terraform init
terraform validate
terraform plan
```

![Terraform Plan](./images/terraform-plan.png)

### Apply Infrastructure

```bash
terraform apply -auto-approve
```

![Terraform Apply](./images/terraform-apply.png)

### Initial Setup

![Terraform Initial](./images/terraform-intial.png)

## 📱 Application Deployment

The application is deployed with:
- 3 replicas for high availability
- ConfigMap for environment configuration
- Health checks (liveness and readiness probes)
- Resource limits and requests
- LoadBalancer service

![Application Running](./images/application.png)

### Docker Image

![Docker Image](./images/docker-image.png)

### Health Endpoint

![Health Check](./images/health-endpoint.png)

### Browser Evidence

![Browser Access](./images/browser-evidence.png)

## 📊 Monitoring Setup

### Prometheus & Grafana Installation

Search for available Prometheus charts:
```bash
helm search repo prometheus-community
```

![Monitoring Stack](./images/monitoring.png)


### Grafana Dashboard

The monitoring setup includes custom Grafana dashboards for application metrics.

![Grafana Dashboard](./images/grafana-dashboard.png)
![Grafana Dashboard](./images/image.png)

### Auto-created Dashboard

![Grafana Auto Dashboard](./images/grafana-dashboard-auto-creation.png)

## 🔍 Logging Setup

### EBS CSI Driver Setup

Associate OIDC provider:
```bash
eksctl utils associate-iam-oidc-provider --cluster $cluster_name --approve
```

Create IAM service account for EBS CSI driver:
```bash
eksctl create iamserviceaccount \
  --name ebs-csi-controller-sa \
  --namespace kube-system \
  --cluster observability \
  --role-name AmazonEKS_EBS_CSI_DriverRole \
  --role-only \
  --attach-policy-arn arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy \
  --approve
```

![EBS CSI Driver](./images/ebs-csi-driver.png)

### Elasticsearch Installation

Add Elastic Helm repository:
```bash
helm repo add elastic https://helm.elastic.co
```

Install Elasticsearch:
```bash
helm install elasticsearch \
  --set replicas=1 \
  --set volumeClaimTemplate.storageClassName=gp2 \
  --set persistence.labels.enabled=true \
  elastic/elasticsearch -n logging
```

Get Elasticsearch credentials:
```bash
# Username
kubectl get secrets --namespace=logging elasticsearch-master-credentials -ojsonpath='{.data.username}' | base64 -d

# Password
kubectl get secrets --namespace=logging elasticsearch-master-credentials -ojsonpath='{.data.password}' | base64 -d
```

### Kibana Installation

Install Kibana with LoadBalancer:
```bash
helm install kibana --set service.type=LoadBalancer elastic/kibana -n logging
```

Get Kibana token:
```bash
kubectl get secrets --namespace=logging kibana-kibana-es-token -ojsonpath='{.data.token}' | base64 -d
```

### Fluent Bit Installation

Add Fluent Helm repository:
```bash
helm repo add fluent https://fluent.github.io/helm-charts

helm install fluent-bit fluent/fluent-bit -f fluentbit-values.yaml -n logging
```

Verify Fluent Bit configuration:
```bash
kubectl -n logging exec -it pod/fluent-bit-pzn7r -- cat /fluent-bit/etc/fluent-bit.conf | grep Match
```

![EFK Stack](./images/EFK.png)

### Log Visualization

![EFK Logs](./images/EFK-logs.png)

## 📈 Horizontal Pod Autoscaling

HPA is configured to automatically scale the application based on CPU/memory utilization.

![HPA Configuration](./images/hpa.png)

## ✅ Verification

### Check all resources:
```bash
kubectl get all -n app
kubectl get all -n monitoring
kubectl get all -n logging
```

### Access Services:
- **Application**: Via LoadBalancer IP
- **Grafana**: Via LoadBalancer IP (admin/admin)
- **Kibana**: Via LoadBalancer IP

## 📁 Project Structure

```bash
.
├── terraform/
│   ├── main.tf              # Main infrastructure
│   ├── monitoring.tf        # Monitoring setup
│   ├── variable.tf          # Variables
│   └── prometheus-values.yaml
├── kubernetes-manifest/
│   ├── hpa.yaml            # Horizontal Pod Autoscaler
│   └── service-monitor.yaml # Prometheus ServiceMonitor
└── images/                  # Documentation images
```

## 🔧 Cleanup

To destroy all resources:
```bash
terraform destroy -auto-approve
```

## 📝 Notes

- Default Grafana credentials: `admin/admin`
- Elasticsearch credentials are auto-generated
- All services use LoadBalancer type for external access
- Resource limits are configured for production use

## 🎓 Key Features Demonstrated

✅ Infrastructure as Code with Terraform  
✅ Kubernetes resource management  
✅ ConfigMap and environment variable injection  
✅ Health checks and probes  
✅ Horizontal Pod Autoscaling  
✅ Monitoring with Prometheus & Grafana  
✅ Centralized logging with EFK stack  
✅ Helm chart deployments  
✅ AWS EKS integration  
✅ Storage provisioning with EBS CSI driver
