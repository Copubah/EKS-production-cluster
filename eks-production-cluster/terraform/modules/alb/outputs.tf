output "namespace" {
  description = "Namespace where the AWS Load Balancer Controller is installed."
  value       = kubernetes_namespace.this.metadata[0].name
}

output "release_name" {
  description = "Helm release name."
  value       = helm_release.aws_load_balancer_controller.name
}
