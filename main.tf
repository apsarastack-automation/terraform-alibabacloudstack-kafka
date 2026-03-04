module "default" {
  source = "./modules/kafka_instance"

  kafka_instance_id = var.kafka_instance_id
  name              = var.name
  spec              = var.spec
  cpu_type          = var.cpu_type
  replicas          = var.replicas
  disk_num          = var.disk_num
  sasl              = var.sasl
  plaintext         = var.plaintext
  vswitch_id        = var.vswitch_id
  vpc_id            = var.vpc_id

  topic_definitions = var.topic_definitions
  sasl_users        = var.sasl_users
  sasl_acls         = var.sasl_acls
}
