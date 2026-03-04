variable "kafka_instance_id" {
  description = "The id of the Kafka instance."
  type        = string
  default     = ""
}

variable "name" {
  description = "The name of the Kafka instance."
  type        = string
  default     = ""
  validation {
    condition     = var.kafka_instance_id != "" || var.name != ""
    error_message = "Either 'kafka_instance_id' (to use an existing instance) or 'name' (to create a new one) must be set. Both cannot be empty/null."
  }
}

variable "spec" {
  description = "The spec of the instance."
  type        = string
  default     = "Broker4C16G"
}

variable "cpu_type" {
  description = "The CPU type of the resource."
  type        = string
  default     = "Intel"
}

variable "replicas" {
  description = "Number of brokers."
  type        = number
  default     = 3
}

variable "disk_num" {
  description = "Number of disks per Broker."
  type        = number
  default     = 2
}

variable "sasl" {
  description = "Enable SASL Access Point Type."
  type        = bool
  default     = false
}

variable "plaintext" {
  description = "Enable PLAINTEXT Access Point Type."
  type        = bool
  default     = true
}

variable "vswitch_id" {
  description = "The ID of an existing VSwitch to attach."
  type        = string
  default     = ""
}

variable "vpc_id" {
  description = "The ID of an existing VPC."
  type        = string
  default     = ""
}

variable "topic_definitions" {
  description = "Map of topic names to their configurations (partition_num, remark)"
  type = map(object({
    partition_num = optional(number, 1)
    remark        = optional(string, "")
  }))
  default = {}
}

variable "sasl_users" {
  description = "Map of SASL usernames to their configurations (password, type)"
  type = map(object({
    password = string
    type     = optional(string, "plain")
  }))
  default = {}
}

variable "sasl_acls" {
  description = "List of SASL ACL configurations"
  type = list(object({
    username                  = string
    acl_resource_type         = string
    acl_resource_name         = string
    acl_resource_pattern_type = string
    acl_operation_type        = string
  }))
  default = []
}
