output "kafka_instance_id" {
  description = "The ID of the Kafka instance."
  value       = local.kafka_instance_id
}

output "kafka_instance_name" {
  description = "The name of the Kafka instance."
  value       = local.kafka_instance_name
}

output "kafka_topic_names" {
  description = "The names of the Kafka topics that were created."
  value       = keys(alibabacloudstack_alikafka_topic.default)
}

output "sasl_plaintext_endpoint" {
  description = "The SASL plaintext endpoint of the instance."
  value       = local.sasl_plaintext_endpoint
}

output "sasl_ssl_endpoint" {
  description = "The SASL SSL endpoint of the instance."
  value       = local.sasl_ssl_endpoint
}

output "sasl_user_ids" {
  description = "The IDs of the created SASL users."
  value       = values(alibabacloudstack_alikafka_sasl_user.default)[*].id
}
