run "validate" {
  command = apply
  module {
    source = "../examples/create-kafka-topics-for-simple-instance"
  }
  variables {
    topic_definitions = {
      secure_topic = { partition_num = 6, remark = "Secure topic" }
    }
  }
  assert {
    condition     = output.kafka_instance_id != ""
    error_message = "Kafka instance creation failed"
  }
  assert {
    condition     = length(output.kafka_topic_names) == 1
    error_message = "The number of topics does not match"
  }
}
