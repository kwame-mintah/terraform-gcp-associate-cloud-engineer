# Kubernetes ------------------------------------
# -----------------------------------------------
# It's kinda cool being to orchestrator all these pods

data "google_client_config" "default" {}

provider "kubernetes" {
  host = "https://${module.gke_cluster.gke_cluster.endpoint}"

  token = data.google_client_config.default.access_token
  cluster_ca_certificate = base64decode(
    module.gke_cluster.gke_cluster.master_auth[0].cluster_ca_certificate
  )
}

resource "kubernetes_namespace_v1" "hello_world_namespace" {
  metadata {
    annotations = {
      name = "hello-world"
    }

    labels = {
      environment = var.environment
    }

    name = "gcp-ace-namespace-${local.org_suffix}"
  }
}

resource "kubernetes_deployment_v1" "hello_world_workload" {
  metadata {
    name = "${var.environment}-hello-world"
    labels = {
      app = "${var.environment}-hello-world"
    }
    namespace = kubernetes_namespace_v1.hello_world_namespace.metadata[0].name
  }

  spec {
    selector {
      match_labels = {
        app = "${var.environment}-hello-world"
      }
    }

    template {
      metadata {
        labels = {
          app = "${var.environment}-hello-world"
        }
      }

      spec {
        container {
          name  = "${var.environment}-hello-world-by-paulbouwer-container"
          image = "ghcr.io/paulbouwer/hello-kubernetes@sha256:1334b75ba21ee791e57aa14c55205d5f1fc9d8f53cbd21eea121d689df2737ad"
          security_context {
            capabilities {
              drop = ["ALL"]
            }
          }
          resources {
            requests = {
              "cpu"    = 0.25
              "memory" = "123Mi"
            }
            limits = {
              "cpu"    = 0.5
              "memory" = "256Mi"
            }
          }

          port {
            container_port = 8181
          }

          liveness_probe {
            period_seconds        = 30
            initial_delay_seconds = 30
            failure_threshold     = 3
            http_get {
              path = "/"
              port = 8181
            }
          }

          readiness_probe {
            period_seconds        = 30
            initial_delay_seconds = 15
            failure_threshold     = 3
            http_get {
              path = "/"
              port = 8181
            }
          }

          image_pull_policy = "Always"

          env {
            name  = "MESSAGE"
            value = "What a wonderful kind of day!"
          }

          env {
            name  = "PORT"
            value = "8181"
          }
        }
      }
    }
  }

  # lifecycle {
  #   ignore_changes = [spec[0].template[0].spec[0].container[0].image] # Ignored as initial docker image will change with future deployment(s)
  # }

  depends_on = [module.gke_cluster, kubernetes_namespace_v1.hello_world_namespace]
}

resource "kubernetes_service_v1" "hello_world_loadbalancer" {
  metadata {
    name      = "${var.environment}-hello-world-loadbalancer"
    namespace = kubernetes_namespace_v1.hello_world_namespace.metadata[0].name
  }

  spec {
    selector = {
      app = kubernetes_deployment_v1.hello_world_workload.spec[0].selector[0].match_labels.app
    }

    port {
      port        = 80
      target_port = kubernetes_deployment_v1.hello_world_workload.spec[0].template[0].spec[0].container[0].port[0].container_port
    }

    type = "LoadBalancer"
  }
}
