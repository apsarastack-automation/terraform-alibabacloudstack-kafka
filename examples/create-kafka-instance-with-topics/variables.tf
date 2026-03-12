variable "instance_name" {
  description = "The name of the Kafka instance to create."
  type        = string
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
    type     = optional(string, "scram")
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
