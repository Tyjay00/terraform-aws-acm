# Terraform AWS ACM Module 🔒

> **Professional SSL/TLS certificate management with AWS Certificate Manager for secure HTTPS connections**

[![Terraform](https://img.shields.io/badge/Terraform-%E2%89%A5%201.3-623CE4?logo=terraform)](https://terraform.io)
[![AWS Provider](https://img.shields.io/badge/AWS%20Provider-%E2%89%A5%205.0-FF9900?logo=amazon-aws)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## 🎯 **Overview**

This Terraform module automates AWS Certificate Manager (ACM) SSL/TLS certificate provisioning, validation, and lifecycle management. Perfect for securing web applications, APIs, and load balancers with industry-standard encryption.

## 🚀 **Features**

### **Core Certificate Management**
- 🔒 **SSL/TLS Certificates** - Automated certificate provisioning
- ✅ **DNS Validation** - Automatic domain validation via Route53
- 🔄 **Auto-Renewal** - Automatic certificate renewal before expiration
- 🌐 **Multi-Domain Support** - Single certificate for multiple domains
- 🎯 **Wildcard Certificates** - Support for subdomain wildcards
- 📊 **Certificate Monitoring** - CloudWatch integration for expiration alerts

### **Advanced Features**
- 🔐 **Cross-Region Support** - Certificates in multiple AWS regions
- 🌍 **Global Distribution** - CloudFront and global load balancer support
- 📈 **Compliance Ready** - SOC, PCI DSS, and HIPAA compliant
- 🛡️ **Security Best Practices** - TLS 1.2+ enforcement
- 📝 **Audit Logging** - Certificate lifecycle tracking
- 🔄 **Import Support** - External certificate import capability

## 📋 **Usage**

### **Single Domain Certificate**
```hcl
module "website_certificate" {
  source = "./terraform-aws-acm"

  domain_name = "example.com"
  zone_id     = "Z123456789ABCDEFGHIJ"
  
  project_name = "my-website"
  environment  = "production"
  
  tags = {
    Application = "website"
    Team        = "frontend"
  }
}
```

### **Multi-Domain Certificate with Wildcards**
```hcl
module "multi_domain_cert" {
  source = "./terraform-aws-acm"

  domain_name = "api.company.com"
  subject_alternative_names = [
    "*.api.company.com",
    "admin.company.com",
    "dashboard.company.com"
  ]
  
  zone_id = "Z123456789ABCDEFGHIJ"
  
  # Validation settings
  validation_method    = "DNS"
  wait_for_validation = true
  validation_timeout  = "10m"
  
  project_name = "company-api"
  environment  = "production"
  
  tags = {
    Application = "api-gateway"
    Team        = "backend"
    CostCenter  = "engineering"
  }
}
```

### **CloudFront Distribution Certificate**
```hcl
# Certificate must be in us-east-1 for CloudFront
module "cloudfront_certificate" {
  source = "./terraform-aws-acm"
  
  providers = {
    aws = aws.us_east_1
  }

  domain_name = "cdn.company.com"
  subject_alternative_names = [
    "*.cdn.company.com",
    "assets.company.com"
  ]
  
  zone_id = data.aws_route53_zone.company.zone_id
  
  # CloudFront specific settings
  key_algorithm        = "RSA_2048"
  validation_method    = "DNS"
  wait_for_validation = true
  
  project_name = "content-delivery"
  environment  = "production"
  
  tags = {
    Application = "cdn"
    Service     = "cloudfront"
    Region      = "global"
  }
}

# Use certificate with CloudFront
resource "aws_cloudfront_distribution" "main" {
  viewer_certificate {
    acm_certificate_arn      = module.cloudfront_certificate.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
  
  # ... other CloudFront configuration
}
```

### **Application Load Balancer Integration**
```hcl
module "alb_certificate" {
  source = "./terraform-aws-acm"

  domain_name = "app.company.com"
  subject_alternative_names = [
    "api.company.com",
    "www.app.company.com"
  ]
  
  zone_id = data.aws_route53_zone.company.zone_id
  
  # ALB configuration
  certificate_transparency_logging_preference = "ENABLED"
  
  project_name = "web-application"
  environment  = "production"
  
  tags = {
    Application = "web-app"
    LoadBalancer = "main-alb"
  }
}

# Use certificate with ALB
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.main.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS-1-2-2017-01"
  certificate_arn   = module.alb_certificate.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }
}
```

### **Certificate with Monitoring and Alerts**
```hcl
module "monitored_certificate" {
  source = "./terraform-aws-acm"

  domain_name = "secure.company.com"
  zone_id     = data.aws_route53_zone.company.zone_id
  
  # Enable monitoring
  enable_certificate_monitoring = true
  expiration_alert_days         = 30
  notification_email           = "security@company.com"
  
  # Certificate transparency
  certificate_transparency_logging_preference = "ENABLED"
  
  project_name = "secure-app"
  environment  = "production"
  
  tags = {
    Security    = "high"
    Compliance  = "required"
    Application = "secure-portal"
  }
}

# Custom CloudWatch alarm for certificate expiration
resource "aws_cloudwatch_metric_alarm" "certificate_expiry" {
  alarm_name          = "${var.project_name}-certificate-expiry"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "DaysToExpiry"
  namespace           = "AWS/CertificateManager"
  period              = "86400"  # Daily
  statistic           = "Average"
  threshold           = "30"     # 30 days
  alarm_description   = "Certificate expires in less than 30 days"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    CertificateArn = module.monitored_certificate.certificate_arn
  }
}
```

## 📝 **Input Variables**

### **Required Variables**
| Name | Description | Type |
|------|-------------|------|
| `domain_name` | Primary domain name for certificate | `string` |
| `zone_id` | Route53 hosted zone ID for validation | `string` |

### **Certificate Configuration**
| Name | Description | Type | Default |
|------|-------------|------|---------|
| `subject_alternative_names` | Additional domain names | `list(string)` | `[]` |
| `validation_method` | Certificate validation method | `string` | `"DNS"` |
| `key_algorithm` | Certificate key algorithm | `string` | `"RSA_2048"` |
| `wait_for_validation` | Wait for certificate validation | `bool` | `true` |
| `validation_timeout` | Validation timeout duration | `string` | `"5m"` |

### **Certificate Features**
| Name | Description | Type | Default |
|------|-------------|------|---------|
| `certificate_transparency_logging_preference` | CT logging preference | `string` | `"ENABLED"` |
| `enable_certificate_monitoring` | Enable expiration monitoring | `bool` | `false` |
| `expiration_alert_days` | Days before expiry to alert | `number` | `30` |

### **Project Configuration**
| Name | Description | Type | Default |
|------|-------------|------|---------|
| `project_name` | Name of the project | `string` | `""` |
| `environment` | Environment (prod/staging/dev) | `string` | `"production"` |
| `tags` | Additional resource tags | `map(string)` | `{}` |

## 📤 **Outputs**

| Name | Description |
|------|-------------|
| `certificate_arn` | ARN of the ACM certificate |
| `certificate_id` | ID of the ACM certificate |
| `certificate_domain_name` | Domain name of the certificate |
| `certificate_subject_alternative_names` | Subject alternative names |
| `certificate_status` | Status of the certificate |
| `validation_records` | Certificate validation DNS records |
| `domain_validation_options` | Domain validation configuration |

## 🏗️ **Architecture**

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Domain Name   │    │   Route53       │    │   ACM           │
│   Request       │────│   DNS Zone      │────│   Certificate   │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                │                        │
                                ▼                        ▼
                       ┌─────────────────┐    ┌─────────────────┐
                       │   DNS           │    │   SSL/TLS       │
                       │   Validation    │    │   Encryption    │
                       └─────────────────┘    └─────────────────┘
                                │                        │
                                ▼                        ▼
                       ┌─────────────────┐    ┌─────────────────┐
                       │   CloudWatch    │    │   Load Balancer │
                       │   Monitoring    │    │   / CloudFront  │
                       └─────────────────┘    └─────────────────┘
```

## 🔒 **Security Best Practices**

### **Certificate Security**
- 🔐 **Strong Encryption** - RSA 2048-bit or ECC P-256 keys
- 🛡️ **TLS 1.2+ Only** - Disable legacy SSL/TLS versions
- 🔄 **Perfect Forward Secrecy** - ECDHE cipher suites
- 📊 **Certificate Transparency** - Public certificate logging

### **Domain Validation**
- ✅ **DNS Validation** - Automated and secure
- 🎯 **Route53 Integration** - Seamless DNS management
- 🔒 **Domain Control** - Verified domain ownership
- 📝 **Audit Trail** - Complete validation history

### **Access Control**
- 🛡️ **IAM Policies** - Restricted certificate access
- 🔐 **Resource Policies** - Cross-account controls
- 📊 **CloudTrail Logging** - All API calls logged
- 🚨 **Anomaly Detection** - Unusual access patterns

## 💰 **Cost Optimization**

### **Pricing Model**
- **Public Certificates**: **FREE** for AWS-issued certificates
- **Private Certificates**: $400/month per private CA + $0.75 per certificate
- **Imported Certificates**: **FREE** (bring your own)

### **Cost Benefits**
- 💰 **No Certificate Fees** - AWS-issued certificates are free
- 🔄 **Auto-Renewal** - No manual renewal costs
- 📊 **Bulk Management** - Single certificate for multiple domains
- 🎯 **Wildcard Support** - Cover unlimited subdomains

## 🧪 **Examples**

Check the [examples](examples/) directory for complete implementations:

- **[Web Application](examples/web-app-certificate/)** - Standard website SSL
- **[API Gateway](examples/api-gateway-certificate/)** - REST API security
- **[CloudFront CDN](examples/cloudfront-certificate/)** - Global content delivery
- **[Multi-Region](examples/multi-region-certificate/)** - Cross-region deployment

## 🔧 **Requirements**

| Name | Version |
|------|---------|
| terraform | >= 1.3.0 |
| aws | >= 5.0 |

## 🧪 **Testing**

```bash
# Validate certificate configuration
terraform validate

# Check certificate status
aws acm describe-certificate \
  --certificate-arn "arn:aws:acm:us-east-1:123456789012:certificate/12345678-1234-1234-1234-123456789012"

# Test SSL configuration
echo | openssl s_client -connect example.com:443 -servername example.com 2>/dev/null | openssl x509 -noout -dates

# Verify certificate chain
curl -I https://example.com
```

## 📊 **Certificate Lifecycle Management**

### **Automated Processes**
- 🔄 **Issuance** - Automatic certificate generation
- ✅ **Validation** - DNS-based domain verification
- 📈 **Deployment** - Integration with AWS services
- 🔄 **Renewal** - Automatic renewal 60 days before expiry

### **Monitoring and Alerts**
```hcl
# Certificate expiration monitoring
resource "aws_cloudwatch_metric_alarm" "cert_expiry" {
  alarm_name          = "certificate-expiring-soon"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "DaysToExpiry"
  namespace           = "AWS/CertificateManager"
  period              = "86400"
  statistic           = "Average"
  threshold           = "30"
  alarm_description   = "Certificate expires within 30 days"
}
```

## 🤝 **Contributing**

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/certificate-enhancement`)
3. Commit your changes (`git commit -m 'Add certificate enhancement'`)
4. Push to the branch (`git push origin feature/certificate-enhancement`)
5. Open a Pull Request

## 📄 **License**

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🏆 **Related Modules**

- **[terraform-aws-route53](../terraform-aws-route53)** - DNS management
- **[terraform-aws-cloudfront](../terraform-aws-cloudfront)** - CDN integration
- **[terraform-aws-networking](../terraform-aws-networking)** - Load balancer setup
- **[terraform-aws-s3](../terraform-aws-s3)** - Static website hosting

---

**🔒 Built for enterprise-grade SSL/TLS certificate management**

> *This module demonstrates advanced ACM integration patterns and certificate security expertise suitable for production environments requiring robust HTTPS encryption.*