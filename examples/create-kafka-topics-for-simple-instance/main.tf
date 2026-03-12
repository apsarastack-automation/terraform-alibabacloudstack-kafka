module "kafka_instance" {
  source            = "../../modules/kafka_instance"
  kafka_instance_id = var.instance_id
  topic_definitions = var.topic_definitions
}
