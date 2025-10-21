terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "3.0.2"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "2.38.0"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

provider "helm" {
  kubernetes = {
    config_path = "~/.kube/config"
  }
}

resource "kubernetes_namespace" "my_namespace" {
  count = length(var.namespace)
  metadata {
    name = var.namespace[count.index]
  }
}

resource "kubernetes_config_map" "my_app_configmap" {
  metadata {
    name      = "my-app-configmap"
    namespace = kubernetes_namespace.my_namespace[0].metadata[0].name
  }
  data = {
    message = "Hello from DevOps Interview!"
  }
}

resource "kubernetes_deployment" "my_deployment" {
  metadata {
    name      = "my-app-deployment"
    namespace = kubernetes_namespace.my_namespace[0].metadata[0].name
  }
  spec {
    replicas = 3
    selector {
      match_labels = {
        app = "my-app"
      }
    }
    template {
      metadata {
        labels = {
          app = "my-app"
        }
        annotations = {
          "prometheus.io/scrape" = "true"
          "prometheus.io/port"   = "8080"
          "prometheus.io/path"   = "/metrics"
        }
      }
      spec {
        container {
          name  = "my-app-container"
          image = "sibasish934/opstree-greet-app:v2"
          env {
            name = "MESSAGE"
            value_from {
              config_map_key_ref {
                name = "my-app-configmap"
                key  = "message"
              }
            }
          }
          env {
            name = "POD_NAME"
            value_from {
              field_ref {
                field_path = "metadata.name"
              }
            }
          }
          port {
            container_port = 8080
          }
          resources {
            limits = {
              memory = "128Mi"
              cpu    = "256m"
            }
            requests = {
              memory = "64Mi"
              cpu    = "128m"
            }
          }
          liveness_probe {
            http_get {
              path = "/health"
              port = 8080
            }
            initial_delay_seconds = 30
            period_seconds        = 10
            timeout_seconds       = 5
            failure_threshold     = 3
          }
          readiness_probe {
            http_get {
              path = "/health"
              port = 8080
            }
            initial_delay_seconds = 30
            period_seconds        = 10
            timeout_seconds       = 5
            failure_threshold     = 3
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "my_service" {
  metadata {
    name      = "my-app-service"
    namespace = kubernetes_namespace.my_namespace[0].metadata[0].name
  }
  spec {
    selector = {
      app = "my-app"
    }
    type = "LoadBalancer"
    port {
      port        = 8080
      target_port = 8080
    }
  }
}

output "service_ip" {
  value = kubernetes_service.my_service.status[0].load_balancer[0].ingress[0].ip
}
