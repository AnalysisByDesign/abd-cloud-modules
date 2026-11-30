# Provides a Target Group resource for use with App Load Balancer resources.
# CORE: main.tf

resource "aws_alb" "this" {
  name               = var.name
  internal           = var.internal
  load_balancer_type = "application"
  security_groups    = var.security_group_ids
  subnets            = var.subnet_ids

  drop_invalid_header_fields = var.drop_invalid_header_fields

  dynamic "access_logs" {
    for_each = var.access_logs_bucket != "" ? [true] : []
    content {
      bucket  = var.access_logs_bucket
      prefix  = var.access_logs_prefix
      enabled = true
    }
  }

  tags = merge(var.common_tags, var.alb_tags, { Name = var.name })
}

resource "aws_lb_listener" "redirect" {
  load_balancer_arn = aws_alb.this.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_alb_listener" "actual" {
  load_balancer_arn = aws_alb.this.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = var.ssl_policy
  certificate_arn   = var.acm_arn

  # Forward to this module's target group, or (default_not_found) answer 404 so that only
  # requests matching a host-header rule reach a target.
  default_action {
    type             = var.default_not_found ? "fixed-response" : "forward"
    target_group_arn = var.default_not_found ? null : aws_alb_target_group.this.arn

    dynamic "fixed_response" {
      for_each = var.default_not_found ? [true] : []
      content {
        content_type = "text/plain"
        message_body = "Not found"
        status_code  = "404"
      }
    }
  }
}

resource "aws_alb_target_group" "this" {
  name        = var.name
  port        = "80"
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = var.target_type

  health_check {
    interval            = var.interval
    path                = var.path
    port                = "80"
    protocol            = "HTTP"
    timeout             = var.timeout
    unhealthy_threshold = var.unhealthy_threshold
    healthy_threshold   = var.healthy_threshold
    matcher             = var.success_code
  }

  stickiness {
    type    = "lb_cookie"
    enabled = var.stickiness_enabled
  }

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [aws_alb.this]
  tags       = merge(var.common_tags, var.alb_tags, { Name = var.name })
}

resource "aws_wafv2_web_acl_association" "this" {
  count        = var.waf_enabled ? 1 : 0
  depends_on   = [aws_alb.this]
  resource_arn = aws_alb.this.arn
  web_acl_arn  = var.waf_web_acl_arn
}
