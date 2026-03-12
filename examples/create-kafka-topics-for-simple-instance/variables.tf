variable "topic_definitions" {
  description = "Map of topic names to their configurations (partition_num, remark)"
  type = map(object({
    partition_num = optional(number, 1)
    remark        = optional(string, "")
  }))
  default = {}
}

variable "instance_id" {
  default = "cluster-private-paas-default"
}