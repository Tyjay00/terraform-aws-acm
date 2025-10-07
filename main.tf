# ACM Certificate for CloudFront (must be in us-east-1)
resource "aws_acm_certificate" "main" {
  count             = var.domain_name != "" ? 1 : 0
  domain_name       = var.domain_name
  subject_alternative_names = var.subject_alternative_names
  validation_method = var.validation_method

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name        = "${var.project_name}-certificate"
    Environment = var.environment
  }
}

# Route53 validation records
resource "aws_route53_record" "validation" {
  for_each = {
    for dvo in var.domain_name != "" ? aws_acm_certificate.main[0].domain_validation_options : [] : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = var.hosted_zone_id
}

# Certificate validation
resource "aws_acm_certificate_validation" "main" {
  count           = var.domain_name != "" && var.validation_method == "DNS" ? 1 : 0
  certificate_arn = aws_acm_certificate.main[0].arn
  validation_record_fqdns = [for record in aws_route53_record.validation : record.fqdn]

  timeouts {
    create = "5m"
  }
}

# Data source for existing certificate (if not creating new one)
data "aws_acm_certificate" "existing" {
  count    = var.use_existing_certificate ? 1 : 0
  domain   = var.domain_name
  statuses = ["ISSUED"]
  
  most_recent = true
}