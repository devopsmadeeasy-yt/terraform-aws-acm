mock_provider "aws" {
  override_resource {
    target          = aws_acm_certificate.web
    override_during = plan
    values = {
      arn = "arn:aws:acm:us-west-2:123456789012:certificate/12345678-1234-1234-1234-123456789012"
      domain_validation_options = [{
        domain_name           = "web.example.com"
        resource_record_name  = "_example.web.example.com."
        resource_record_type  = "CNAME"
        resource_record_value = "_example.acm-validations.aws."
      }]
    }
  }
  override_resource {
    target          = aws_route53_record.validation
    override_during = plan
    values = { fqdn = "_example.web.example.com" }
  }
}

variables {
  region           = "us-west-2"
  domain_name      = "web.example.com"
  zone_id          = "Z1234567890ABC"
  alb_arn          = "arn:aws:elasticloadbalancing:us-west-2:123456789012:loadbalancer/app/dev/1234567890abcdef"
  target_group_arn = "arn:aws:elasticloadbalancing:us-west-2:123456789012:targetgroup/dev/1234567890abcdef"
}

run "dns_contract" {
  command = plan
  assert {
    condition = (aws_acm_certificate.web.validation_method == "DNS" &&
      aws_acm_certificate.web.domain_name == var.domain_name &&
      aws_route53_record.validation.zone_id == var.zone_id &&
      aws_route53_record.validation.type == "CNAME" &&
      one(aws_route53_record.validation.records) == "_example.acm-validations.aws." &&
      one(aws_acm_certificate_validation.web.validation_record_fqdns) == "_example.web.example.com")
    error_message = "The validation record must carry the ACM-provided CNAME."
  }
}

run "https_contract" {
  command = plan
  assert {
    condition = (aws_lb_listener.https.port == 443 &&
      aws_lb_listener.https.protocol == "HTTPS" &&
      aws_lb_listener.https.certificate_arn == aws_acm_certificate_validation.web.certificate_arn &&
      aws_lb_listener.https.default_action[0].target_group_arn == var.target_group_arn)
    error_message = "Expected validated certificate and HTTPS target routing."
  }
}
