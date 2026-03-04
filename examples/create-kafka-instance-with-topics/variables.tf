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
