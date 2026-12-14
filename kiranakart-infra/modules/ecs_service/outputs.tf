output "alb_dns_name" { value = module.alb.dns_name }
output "alb_arn" { value = module.alb.arn }
output "cluster_name" { value = module.cluster.name }
output "task_security_group_id" { value = aws_security_group.tasks.id }
output "web_service_name" { value = aws_ecs_service.web.name }
output "worker_service_name" { value = aws_ecs_service.worker.name }
