# --- Data Sources ---

data "alibabacloudstack_zones" "default" {
  available_resource_creation = "VSwitch"
}

data "alibabacloudstack_alikafka_instances" "default" {
  ids = [coalesce(var.kafka_instance_id, "fake_id")]
}

locals {
  # Determine if we need to create a new instance
  create_instance = var.kafka_instance_id == ""

}

# --- Kafka Instance Resource ---

resource "alibabacloudstack_alikafka_instance" "default" {
  count      = local.create_instance ? 1 : 0
  name       = var.name
  zone_id    = data.alibabacloudstack_zones.default.zones[0].id
  spec       = var.spec
  cup_type   = var.cpu_type
  replicas   = var.replicas
  disk_num   = var.disk_num
  sasl       = var.sasl
  plaintext  = var.plaintext
  vswitch_id = var.vswitch_id != "" ? var.vswitch_id : null
  vpc_id     = var.vpc_id != "" ? var.vpc_id : null

  lifecycle {
    precondition {
      condition     = !local.create_instance || var.name != "" # 创建时 name 必须非空
      error_message = "When creating a new Kafka instance (kafka_instance_id is empty), 'name' must be provided."
    }
  }
}

locals {

  kafka_instance_id = local.create_instance ? try(alibabacloudstack_alikafka_instance.default[0].id, "") : data.alibabacloudstack_alikafka_instances.default.ids[0]

  kafka_instance_name = local.create_instance ? try(alibabacloudstack_alikafka_instance.default[0].name, "") : data.alibabacloudstack_alikafka_instances.default.instances[0].name

  sasl_plaintext_endpoint = local.create_instance ? try(alibabacloudstack_alikafka_instance.default[0].sasl_plaintext_endpoint, []) : data.alibabacloudstack_alikafka_instances.default.instances[0].sasl_plaintext_endpoint

  sasl_ssl_endpoint = local.create_instance ? try(alibabacloudstack_alikafka_instance.default[0].sasl_ssl_endpoint, []) : data.alibabacloudstack_alikafka_instances.default.instances[0].sasl_ssl_endpoint
}

# --- Kafka Topic Resources ---

resource "alibabacloudstack_alikafka_topic" "default" {
  for_each = var.topic_definitions

  instance_id   = local.kafka_instance_id
  topic         = each.key
  partition_num = each.value.partition_num
  remark        = each.value.remark
  local_topic   = true
  compact_topic = false
}

# --- Kafka SASL User Resources ---

resource "alibabacloudstack_alikafka_sasl_user" "default" {
  for_each = var.sasl_users

  instance_id = local.kafka_instance_id
  username    = each.key
  password    = each.value.password
  type        = each.value.type
}

# --- Kafka SASL ACL Resources ---

resource "alibabacloudstack_alikafka_sasl_acl" "default" {
  count = length(var.sasl_acls)

  instance_id               = local.kafka_instance_id
  username                  = var.sasl_acls[count.index].username
  acl_resource_type         = var.sasl_acls[count.index].acl_resource_type
  acl_resource_name         = var.sasl_acls[count.index].acl_resource_name
  acl_resource_pattern_type = var.sasl_acls[count.index].acl_resource_pattern_type
  acl_operation_type        = var.sasl_acls[count.index].acl_operation_type
}
