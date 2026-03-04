output "kafka_instance_id" {
  description = "The ID of the Kafka instance."
  value       = module.kafka_instance.kafka_instance_id
}

output "kafka_instance_name" {
  description = "The name of the Kafka instance."
  value       = module.kafka_instance.kafka_instance_name
}

output "kafka_topic_names" {
  description = "The names of the Kafka topics."
  value       = module.kafka_instance.kafka_topic_names
}

output "sasl_plaintext_endpoint" {
  description = "The SASL plaintext endpoint of the instance."
  value       = module.kafka_instance.sasl_plaintext_endpoint
}

output "sasl_ssl_endpoint" {
  description = "The SASL SSL endpoint of the instance."
  value       = module.kafka_instance.sasl_ssl_endpoint
}

output "sasl_user_ids" {
  description = "The IDs of the created SASL users."
  value       = module.kafka_instance.sasl_user_ids
}
