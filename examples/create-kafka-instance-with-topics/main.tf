module "kafka_instance" {
  source            = "../../modules/kafka_instance"
  name              = var.instance_name
  spec              = var.spec
  cpu_type          = var.cpu_type
  topic_definitions = var.topic_definitions
}
