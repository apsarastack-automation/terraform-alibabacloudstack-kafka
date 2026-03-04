# Kafka Instance with Topics

This example creates a new Kafka instance with multiple topics.

## Usage

1. Configure variables (via `terraform.tfvars` or CLI):
   ```hcl
   instance_name = "my-kafka-instance"
   zone_id       = "cn-hangzhou-a"
   topic_definitions = {
     user_topic = {
       partition_num = 12
       remark        = "User events topic"
     }
     order_topic = {
       partition_num = 8
       remark        = "Order events topic"
     }
   }
   ```
2. Run:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

3. Clean up:
   ```bash
   terraform destroy
   ```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.6 |

## Provider

| Name | Version |
|------|---------|
| alibabacloudstack | >= 3.18.24, < 3.19.0 |

## Module

| Name | Source | Version |
|------|--------|---------|
| kafka_instance | ../../modules/kafka_instance | n/a |

## Resources Managed

| Name | Type |
|------|------|
| Kafka instance | alibabacloudstack_alikafka_instance |
| Kafka topics | alibabacloudstack_alikafka_topic |

## Input Variables

| Name | Description | Type | Example | Required |
|------|-------------|------|---------|----------|
| instance_name | Name of the new Kafka instance to create. | string | "tfkafka1" | Yes |
| zone_id | The zone ID of the instance. | string | "cn-hangzhou-a" | No |
| spec | The spec of the instance. | string | "Broker4C16G" | No |
| cpu_type | The CPU type of the resource. | string | "Intel" | No |
| topic_definitions | Map of topic names to their configurations. | map(object) | See below | No |

Example `topic_definitions`:
```hcl
{
  topic1 = {
    partition_num = 12
    remark        = "Topic for application events"
  }
  topic2 = {
    partition_num = 6
    remark        = "Topic for logs"
  }
}
```

## Output Variables

| Name | Description |
|------|-------------|
| kafka_instance_id | ID of the created Kafka instance. |
| kafka_instance_name | Name of the created Kafka instance. |
| kafka_topic_names | List of created topic names. |
| sasl_plaintext_endpoint | SASL plaintext endpoint. |
| sasl_ssl_endpoint | SASL SSL endpoint. |

## Notes

- This example creates a new Kafka instance and topics.
- Once a topic is created, its partition number cannot be reduced (only increased).
