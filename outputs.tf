output "certificate_arn" {
  value = aws_acm_certificate_validation.web.certificate_arn
}
output "listener_arn" {
  value = aws_lb_listener.https.arn
}
