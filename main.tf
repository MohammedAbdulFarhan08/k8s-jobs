variable "namespace" {
  description = "K8s namespace where cronjob is deployed"
  type        = string
}

variable "image" {
  description = "Container image for DSW cronjob"
  type        = string
}

variable "schedule" {
  description = "Cron schedule"
  type        = string
  default     = "0 3 * * *"
}



resource "kubernetes_secret" "dsw_cron_secret" {
  metadata {
    name      = "dsw-cron-secret"
    namespace = var.namespace
  }

  type = "Opaque"

  data = {
    mongo_db_username   = var.mongo_user
    mongo_db_password   = var.mongo_password
    mongo_db_task_server = var.mongo_server
    mongo_db_task_port  = var.mongo_port
  }
}


resource "kubernetes_cron_job_v1" "dsw" {
  metadata {
    name      = "dsw-cronjob"
    namespace = var.namespace
  }

  spec {
    schedule                   = var.schedule
    successful_jobs_history_limit = 3
    failed_jobs_history_limit     = 2

    job_template {
      spec {
        template {
          spec {
            restart_policy = "OnFailure"

            container {
              name  = "dsw-cronjob"
              image = var.image

              image_pull_policy = "IfNotPresent"

              env {
                name = "MONGO_USER"
                value_from {
                  secret_key_ref {
                    name = "dsw-cron-secret"
                    key  = "mongo.db.username"
                  }
                }
              }

              env {
                name = "MONGO_PASSWORD"
                value_from {
                  secret_key_ref {
                    name = "dsw-cron-secret"
                    key  = "mongo.db.password"
                  }
                }
              }

              env {
                name = "MONGO_SERVER"
                value_from {
                  secret_key_ref {
                    name = "dsw-cron-secret"
                    key  = "mongo.db.task.server"
                  }
                }
              }

              env {
                name = "MONGO_PORT"
                value_from {
                  secret_key_ref {
                    name = "dsw-cron-secret"
                    key  = "mongo.db.task.port"
                  }
                }
              }

              env {
                name = "ESATS_CONSUMERID"
                value_from {
                  secret_key_ref {
                    name = "esats-creds"
                    key  = "esats.consumerid"
                  }
                }
              }

              env {
                name = "ESATS_SECRET"
                value_from {
                  secret_key_ref {
                    name = "esats-creds"
                    key  = "esats.secret"
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}



