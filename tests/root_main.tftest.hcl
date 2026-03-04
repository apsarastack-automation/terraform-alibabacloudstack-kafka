run "validate" {
  command = apply
  module {
    source = "../"
  }
  variables {
    name        = "tfkafka"
    topic_definitions = {
      test_topic = {
        partition_num = 6
        remark        = "Test topic"
      }
    }
  }

  assert {
    condition     = output.kafka_instance_id != ""
    error_message = "Kafka instance ID should not be empty."
  }

  assert {
    condition     = output.kafka_instance_name == "tfkafka"
    error_message = "Kafka instance name should match the input."
  }

  assert {
    condition     = length(output.kafka_topic_names) == 1
    error_message = "Exactly one topic should be created."
  }
}
