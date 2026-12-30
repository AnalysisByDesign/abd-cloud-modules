# compute/launch-template

Creates an EC2 launch template for use with an Auto Scaling Group. Configures instance type, AMI, key pair, security groups, IAM instance profile, EBS volume settings, and user data.

## Overview

User data is passed as a base64-encoded script, allowing arbitrary instance initialisation logic (install packages, pull application code, register with configuration management, etc.). The launch template is versioned by AWS — the ASG module always references `$Latest`, so updates to the launch template automatically become available for new instances on the next scale-out event.

## Usage

```hcl
module "app_lt" {
  source = "git@github.com:AnalysisByDesign/abd-cloud-modules.git//compute/launch-template?ref=v1.0.0"

  name                    = "my-app"
  ami_id                  = data.aws_ami.amazon_linux.id
  instance_type           = "t3.medium"
  key_name                = module.ssh_key.key_name
  security_group_ids      = [module.app_sg.id]
  iam_instance_profile    = module.app_role.instance_profile_name
  user_data               = base64encode(templatefile("./scripts/userdata.sh", { env = "prod" }))
  common_tags             = local.common_tags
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
| [aws_launch_template.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/launch_template) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_ami_id"></a> [ami\_id](#input\_ami\_id) | The AMI ID to use for the EC2 instances, or resolve:ssm:<parameter> to resolve an SSM parameter at each launch | `string` | n/a | yes |
| <a name="input_common_tags"></a> [common\_tags](#input\_common\_tags) | A map of tags to add to all resources | `map(string)` | n/a | yes |
| <a name="input_cpu_credits"></a> [cpu\_credits](#input\_cpu\_credits) | CPU credit option for burstable instance types (standard or unlimited). null leaves the credit specification out | `string` | `"unlimited"` | no |
| <a name="input_detailed_monitoring"></a> [detailed\_monitoring](#input\_detailed\_monitoring) | 1-minute EC2 detailed monitoring, billed like custom metrics. Off: basic 5-minute metrics, free. Status checks are 1-minute either way | `bool` | `false` | no |
| <a name="input_disable_api_termination"></a> [disable\_api\_termination](#input\_disable\_api\_termination) | Disable API termination of instance | `bool` | `false` | no |
| <a name="input_ec2_instance_type"></a> [ec2\_instance\_type](#input\_ec2\_instance\_type) | The EC2 instance type to build | `string` | `"t3.micro"` | no |
| <a name="input_iam_profile_id"></a> [iam\_profile\_id](#input\_iam\_profile\_id) | IAM instance profile to use for EC2 instances | `string` | `""` | no |
| <a name="input_metadata_http_put_response_hop_limit"></a> [metadata\_http\_put\_response\_hop\_limit](#input\_metadata\_http\_put\_response\_hop\_limit) | IMDS PUT response hop limit (1 to 64). 1 blocks containers on a bridge network from the instance metadata | `number` | `null` | no |
| <a name="input_metadata_http_tokens"></a> [metadata\_http\_tokens](#input\_metadata\_http\_tokens) | IMDS token setting (required or optional). null, with a null hop limit, leaves metadata options at the AMI's defaults | `string` | `null` | no |
| <a name="input_name"></a> [name](#input\_name) | The name prefix of the EC2 instances | `string` | n/a | yes |
| <a name="input_require_public_ip"></a> [require\_public\_ip](#input\_require\_public\_ip) | Do the EC2 resources need a public IP (auto-assigned on the primary network interface) | `bool` | `false` | no |
| <a name="input_security_group_ids"></a> [security\_group\_ids](#input\_security\_group\_ids) | A list of security group ids for the auto-scaling instance | `list(string)` | n/a | yes |
| <a name="input_shutdown_behavior"></a> [shutdown\_behavior](#input\_shutdown\_behavior) | What a shutdown from inside the instance does: stop or terminate. An Auto Scaling group cannot launch Spot instances with stop | `string` | `"stop"` | no |
| <a name="input_ssh_key_name"></a> [ssh\_key\_name](#input\_ssh\_key\_name) | SSH key name to apply | `string` | `""` | no |
| <a name="input_user_data_script"></a> [user\_data\_script](#input\_user\_data\_script) | User data script to inject into the launch template | `string` | `""` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | The ID of the launch template |
| <a name="output_latest_version"></a> [latest\_version](#output\_latest\_version) | The latest version of the launch template |
| <a name="output_name"></a> [name](#output\_name) | The name of the launch template |
<!-- END_TF_DOCS -->
