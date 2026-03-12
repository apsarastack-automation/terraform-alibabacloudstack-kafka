module "kafka_instance" {
  source            = "../../modules/kafka_instance"
  name              = var.instance_name
  spec              = var.spec
  cpu_type          = var.cpu_type
  sasl              = true
  plaintext         = true
  topic_definitions = var.topic_definitions
  sasl_users        = var.sasl_users
  sasl_acls         = var.sasl_acls
}
