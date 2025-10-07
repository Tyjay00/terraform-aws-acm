output "certificate_arn" {
  description = "The ARN of the certificate"
  value       = var.use_existing_certificate ? data.aws_acm_certificate.existing[0].arn : (var.domain_name != "" ? aws_acm_certificate.main[0].arn : "")
}

output "certificate_status" {
  description = "Status of the certificate"
  value       = var.use_existing_certificate ? data.aws_acm_certificate.existing[0].status : (var.domain_name != "" ? aws_acm_certificate.main[0].status : "")
}

output "certificate_domain_name" {
  description = "Domain name of the certificate"
  value       = var.domain_name
}

output "validation_record_fqdns" {
  description = "FQDN list of validation records"
  value       = var.domain_name != "" && var.validation_method == "DNS" ? [for record in aws_route53_record.validation : record.fqdn] : []
}