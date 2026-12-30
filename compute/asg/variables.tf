# --------------------------------------------------------------------------------------------
# REQUIRED PARAMETERS
# You must provide a value for each of these parameters.
# --------------------------------------------------------------------------------------------

variable "name" {
  description = "The name prefix of the EC2 instances"
  type        = string
}

variable "launch_template_id" {
  description = "Launch template_id to use"
  type        = string
}

variable "launch_template_version" {
  description = "Launch template version to use"
  type        = string
  default     = "$Latest"
}

variable "subnet_ids" {
  description = "The VPC subnet ids to deploy instances into"
  type        = list(string)
}

variable "tag_map" {
  description = "A list of tag maps to add to all resources"
  type        = list(any)
}

# --------------------------------------------------------------------------------------------
# OPTIONAL PARAMETERS
# These parameters have reasonable defaults.
# --------------------------------------------------------------------------------------------

variable "min_size" {
  description = "Minimum size of the autoscaling group"
  type        = string
  default     = "1"
}

variable "desired_capacity" {
  description = "Desired size of the autoscaling group. Set null when something else owns it (e.g. ECS managed scaling), so Terraform leaves the live value alone"
  type        = string
  default     = "1"
}

variable "max_size" {
  description = "Maximum size of the autoscaling group"
  type        = string
  default     = "1"
}

variable "default_cooldown" {
  description = "Cooldown period before allowing another autoscaling action"
  type        = string
  default     = "120"
}

variable "health_check_grace_period" {
  description = "Maximum"
  type        = string
  default     = "240"
}

variable "health_check_type" {
  description = "Maximum"
  type        = string
  default     = "ELB"
}

variable "capacity_timeout" {
  description = "Maximum"
  type        = string
  default     = "600s"
}

variable "force_delete" {
  description = "Force delete of autoscaling group if instances not terminating"
  type        = string
  default     = "false"
}

variable "termination_policies" {
  description = "Termination policies to apply to instances"
  type        = list(string)
  default     = ["default"]
}

#variable "load_balancer_ids" {
#  description = "Load balancer ids to attach instances to"
#  type        = "list"
#  default     = []
#}

variable "target_group_arns" {
  description = "Load balancer arns to attach instances to"
  type        = list(string)
  default     = []
}

variable "delete_timeout" {
  description = "Delete timeout setting"
  type        = string
  default     = "15m"
}

variable "enable_instance_refresh" {
  description = "Automatically trigger a rolling instance refresh when the launch template changes"
  type        = bool
  default     = false
}

variable "instance_refresh_min_healthy_percentage" {
  description = "Minimum percentage of instances that must remain healthy during an instance refresh"
  type        = number
  default     = 100
}

variable "instance_refresh_max_healthy_percentage" {
  description = "Maximum percentage of the desired capacity in service during an instance refresh. Above 100 (with a min of 100) launches replacements before terminating the old instances"
  type        = number
  default     = 110
}

variable "initial_lifecycle_hooks" {
  description = "Lifecycle hooks to create with the ASG, e.g. an autoscaling:EC2_INSTANCE_LAUNCHING hook that the instance completes itself once ready"
  type = list(object({
    name                    = string
    lifecycle_transition    = string
    default_result          = optional(string, "ABANDON")
    heartbeat_timeout       = optional(number, 300)
    notification_metadata   = optional(string)
    notification_target_arn = optional(string)
    role_arn                = optional(string)
  }))
  default = []
}

variable "instance_refresh_instance_warmup" {
  description = "Seconds to wait after a new instance comes in service before moving on during an instance refresh"
  type        = number
  default     = null
}

variable "instance_refresh_scale_in_protected_instances" {
  description = "What an instance refresh does with instances protected from scale in: Refresh, Ignore or Wait. null keeps the provider default (Ignore). ECS hosts with managed termination protection need Refresh"
  type        = string
  default     = null

  validation {
    condition     = var.instance_refresh_scale_in_protected_instances == null || contains(["Refresh", "Ignore", "Wait"], coalesce(var.instance_refresh_scale_in_protected_instances, "Ignore"))
    error_message = "instance_refresh_scale_in_protected_instances must be Refresh, Ignore or Wait."
  }
}

variable "protect_from_scale_in" {
  description = "Protect new instances from scale in. Required by ECS capacity providers with managed termination protection"
  type        = bool
  default     = false
}

variable "instance_refresh_triggers" {
  description = "List of property name changes to trigger a refresh"
  type        = list(string)
  default     = []
}

variable "enabled_metrics" {
  description = "What metrics to monitor"
  type        = list(string)

  default = [
    "GroupMinSize",
    "GroupMaxSize",
    "GroupDesiredCapacity",
    "GroupInServiceInstances",
    "GroupPendingInstances",
    "GroupStandbyInstances",
    "GroupTerminatingInstances",
    "GroupTotalInstances",
  ]
}

variable "spot_instance_types" {
  description = "Run the group on Spot only, choosing from these instance types (they override the launch template's). null runs the launch template's type On-Demand. There is no fallback to On-Demand"
  type        = list(string)
  default     = null

  validation {
    condition     = var.spot_instance_types == null || length(coalesce(var.spot_instance_types, [])) > 0
    error_message = "spot_instance_types must be null or name at least one instance type."
  }
}

variable "spot_allocation_strategy" {
  description = "How Spot picks among the instance types. price-capacity-optimized weighs price and spare capacity. capacity-optimized-prioritized prefers the types in the order listed, as far as capacity allows"
  type        = string
  default     = "price-capacity-optimized"

  validation {
    condition     = contains(["price-capacity-optimized", "capacity-optimized", "capacity-optimized-prioritized"], var.spot_allocation_strategy)
    error_message = "spot_allocation_strategy must be price-capacity-optimized, capacity-optimized or capacity-optimized-prioritized."
  }
}
