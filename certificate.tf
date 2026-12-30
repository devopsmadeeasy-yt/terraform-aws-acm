resource "aws_acm_certificate" "web" {
  domain_name       = var.domain_name
  validation_method = "DNS"
  tags              = { Environment = "dev" }
  lifecycle {
    create_before_destroy = true
  }
}
