run "setup_instance" {
  command = apply
  module {
    source = "./setup_instance/simple_vpc"
  }
  variables {
    name = "tftest"
  }
}


run "validate" {
  command = apply
  module {
    source = "../examples/create-kafka-instance-with-topics"
  }
  variables {
    instance_name = "tfkafka1"
    topic_definitions = {
      topic1 = { partition_num = 6, remark = "Test topic 1" }
      topic2 = { partition_num = 8, remark = "Test topic 2" }
    }
    vpc_id     = run.setup_instance.vpc_id
    vswitch_id = run.setup_instance.vswitch_id
  }
  assert {
    condition     = output.kafka_instance_id != ""
    error_message = "Kafka instance creation failed"
  }
  assert {
    condition     = length(output.kafka_topic_names) == 2
    error_message = "The number of topics does not match"
  }
}
