// This is monitoring setup using the prometheus and grafana. 

resource "helm_release" "prometheus_operator" {
  name       = "prometheus"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = kubernetes_namespace.my_namespace[1].metadata[0].name

  values = [
    templatefile("${path.module}/prometheus-values.yaml", {
      grafana_admin_password = var.grafana_admin_password
    })
  ]

  depends_on = [kubernetes_namespace.my_namespace[1]]
}


resource "kubernetes_config_map" "grafana_dashboard" {
  metadata {
    name      = "my-app-dashboard"
    namespace = kubernetes_namespace.my_namespace[1].metadata[0].name
    labels = {
      grafana_dashboard = "1"
    }
  }

  data = {
    "my-app-dashboard.json" = file("${path.module}/grafana-dashboard.json")
  }

  depends_on = [helm_release.prometheus_operator]
}

output "grafana_admin_user" {
  value       = "admin"
  description = "Grafana admin username"
}

output "grafana_load_balancer_ip" {
  value       = kubernetes_service.grafana.status.load_balancer.ingress[0].ip
  description = "Grafana load balancer IP"
}
