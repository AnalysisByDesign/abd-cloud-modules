# compute/asg

Creates an EC2 Auto Scaling Group that references an existing launch template by ID.

## Overview

The ASG is configured with minimum, maximum, and desired instance counts. It uses a launch template reference (`$Latest` version) and supports attaching to load balancer target groups. Instance tags are propagated to launched instances via the `tags` block. Health checks default to `EC2` type but can be switched to `ELB` for load-balanced workloads.

This module is intended to be used alongside `compute/launch-template` — the launch template is created separately and its ID is passed to this module.

## Usage

```hcl
module "app_asg" {
  source = "git@github.com:AnalysisByDesign/abd-cloud-modules.git//compute/asg?ref=v1.0.0"

  name               = "my-app"
  min_size           = 1
  max_size           = 4
  desired_capacity   = 2
  launch_template_id = module.launch_template.id
  subnet_ids         = module.vpc.private_subnet_ids
  target_group_arns  = [module.alb.target_group_arn]
  common_tags        = local.common_tags
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.15.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.75.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_autoscaling_group.asg](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/autoscaling_group) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_capacity_timeout"></a> [capacity\_timeout](#input\_capacity\_timeout) | Maximum | `string` | `"600s"` | no |
| <a name="input_default_cooldown"></a> [default\_cooldown](#input\_default\_cooldown) | Cooldown period before allowing another autoscaling action | `string` | `"120"` | no |
| <a name="input_delete_timeout"></a> [delete\_timeout](#input\_delete\_timeout) | Delete timeout setting | `string` | `"15m"` | no |
| <a name="input_desired_capacity"></a> [desired\_capacity](#input\_desired\_capacity) | Desired size of the autoscaling group. Set null when something else owns it (e.g. ECS managed scaling), so Terraform leaves the live value alone | `string` | `"1"` | no |
| <a name="input_enable_instance_refresh"></a> [enable\_instance\_refresh](#input\_enable\_instance\_refresh) | Automatically trigger a rolling instance refresh when the launch template changes | `bool` | `false` | no |
| <a name="input_enabled_metrics"></a> [enabled\_metrics](#input\_enabled\_metrics) | What metrics to monitor | `list(string)` | <pre>[<br/>  "GroupMinSize",<br/>  "GroupMaxSize",<br/>  "GroupDesiredCapacity",<br/>  "GroupInServiceInstances",<br/>  "GroupPendingInstances",<br/>  "GroupStandbyInstances",<br/>  "GroupTerminatingInstances",<br/>  "GroupTotalInstances"<br/>]</pre> | no |
| <a name="input_force_delete"></a> [force\_delete](#input\_force\_delete) | Force delete of autoscaling group if instances not terminating | `string` | `"false"` | no |
| <a name="input_health_check_grace_period"></a> [health\_check\_grace\_period](#input\_health\_check\_grace\_period) | Maximum | `string` | `"240"` | no |
| <a name="input_health_check_type"></a> [health\_check\_type](#input\_health\_check\_type) | Maximum | `string` | `"ELB"` | no |
| <a name="input_initial_lifecycle_hooks"></a> [initial\_lifecycle\_hooks](#input\_initial\_lifecycle\_hooks) | Lifecycle hooks to create with the ASG, e.g. an autoscaling:EC2\_INSTANCE\_LAUNCHING hook that the instance completes itself once ready | <pre>list(object({<br/>    name                    = string<br/>    lifecycle_transition    = string<br/>    default_result          = optional(string, "ABANDON")<br/>    heartbeat_timeout       = optional(number, 300)<br/>    notification_metadata   = optional(string)<br/>    notification_target_arn = optional(string)<br/>    role_arn                = optional(string)<br/>  }))</pre> | `[]` | no |
| <a name="input_instance_refresh_instance_warmup"></a> [instance\_refresh\_instance\_warmup](#input\_instance\_refresh\_instance\_warmup) | Seconds to wait after a new instance comes in service before moving on during an instance refresh | `number` | `null` | no |
| <a name="input_instance_refresh_max_healthy_percentage"></a> [instance\_refresh\_max\_healthy\_percentage](#input\_instance\_refresh\_max\_healthy\_percentage) | Maximum percentage of the desired capacity in service during an instance refresh. Above 100 (with a min of 100) launches replacements before terminating the old instances | `number` | `110` | no |
| <a name="input_instance_refresh_min_healthy_percentage"></a> [instance\_refresh\_min\_healthy\_percentage](#input\_instance\_refresh\_min\_healthy\_percentage) | Minimum percentage of instances that must remain healthy during an instance refresh | `number` | `100` | no |
| <a name="input_instance_refresh_scale_in_protected_instances"></a> [instance\_refresh\_scale\_in\_protected\_instances](#input\_instance\_refresh\_scale\_in\_protected\_instances) | What an instance refresh does with instances protected from scale in: Refresh, Ignore or Wait. null keeps the provider default (Ignore). ECS hosts with managed termination protection need Refresh | `string` | `null` | no |
| <a name="input_instance_refresh_triggers"></a> [instance\_refresh\_triggers](#input\_instance\_refresh\_triggers) | List of property name changes to trigger a refresh | `list(string)` | `[]` | no |
| <a name="input_launch_template_id"></a> [launch\_template\_id](#input\_launch\_template\_id) | Launch template\_id to use | `string` | n/a | yes |
| <a name="input_launch_template_version"></a> [launch\_template\_version](#input\_launch\_template\_version) | Launch template version to use | `string` | `"$Latest"` | no |
| <a name="input_max_size"></a> [max\_size](#input\_max\_size) | Maximum size of the autoscaling group | `string` | `"1"` | no |
| <a name="input_min_size"></a> [min\_size](#input\_min\_size) | Minimum size of the autoscaling group | `string` | `"1"` | no |
| <a name="input_name"></a> [name](#input\_name) | The name prefix of the EC2 instances | `string` | n/a | yes |
| <a name="input_protect_from_scale_in"></a> [protect\_from\_scale\_in](#input\_protect\_from\_scale\_in) | Protect new instances from scale in. Required by ECS capacity providers with managed termination protection | `bool` | `false` | no |
| <a name="input_spot_allocation_strategy"></a> [spot\_allocation\_strategy](#input\_spot\_allocation\_strategy) | How Spot picks among the instance types. price-capacity-optimized weighs price and spare capacity. capacity-optimized-prioritized prefers the types in the order listed, as far as capacity allows | `string` | `"price-capacity-optimized"` | no |
| <a name="input_spot_instance_types"></a> [spot\_instance\_types](#input\_spot\_instance\_types) | Run the group on Spot only, choosing from these instance types (they override the launch template's). null runs the launch template's type On-Demand. There is no fallback to On-Demand | `list(string)` | `null` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | The VPC subnet ids to deploy instances into | `list(string)` | n/a | yes |
| <a name="input_tag_map"></a> [tag\_map](#input\_tag\_map) | A list of tag maps to add to all resources | `list(any)` | n/a | yes |
| <a name="input_target_group_arns"></a> [target\_group\_arns](#input\_target\_group\_arns) | Load balancer arns to attach instances to | `list(string)` | `[]` | no |
| <a name="input_termination_policies"></a> [termination\_policies](#input\_termination\_policies) | Termination policies to apply to instances | `list(string)` | <pre>[<br/>  "default"<br/>]</pre> | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | The arn of the AutoScaling Group |
| <a name="output_id"></a> [id](#output\_id) | The ID of the AutoScaling Group |
| <a name="output_name"></a> [name](#output\_name) | The name of the AutoScaling Group |
<!-- END_TF_DOCS -->
