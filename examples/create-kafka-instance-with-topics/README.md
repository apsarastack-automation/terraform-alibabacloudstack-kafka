# Kafka Instance with SASL Authentication

This example creates a new Kafka instance with SASL authentication enabled, including topics, SASL users, and ACLs.

## Usage

1. Configure variables (via `terraform.tfvars` or CLI):
   ```hcl
   instance_name = "my-secure-kafka"
   zone_id       = "cn-hangzhou-a"
   topic_definitions = {
     secure_topic = {
       partition_num = 8
       remark        = "Secure topic for SASL"
     }
   }
   sasl_users = {
     producer = {
       password = "SecurePassword123!"
       type     = "scram"
     }
     consumer = {
       password = "SecurePassword456!"
       type     = "scram"
     }
   }
   sasl_acls = [
     {
       username                  = "producer"
       acl_resource_type         = "Topic"
       acl_resource_name         = "secure_topic"
       acl_resource_pattern_type = "LITERAL"
       acl_operation_type        = "Write"
     },
     {
       username                  = "consumer"
       acl_resource_type         = "Topic"
       acl_resource_name         = "secure_topic"
       acl_resource_pattern_type = "LITERAL"
       acl_operation_type        = "Read"
     }
   ]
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
| Kafka SASL users | alibabacloudstack_alikafka_sasl_user |
| Kafka SASL ACLs | alibabacloudstack_alikafka_sasl_acl |

## Input Variables

| Name | Description | Type | Example | Required |
|------|-------------|------|---------|----------|
| instance_name | Name of the new Kafka instance to create. | string | "tfkafka-sasl" | Yes |
| zone_id | The zone ID of the instance. | string | "cn-hangzhou-a" | No |
| spec | The spec of the instance. | string | "Broker4C16G" | No |
| cpu_type | The CPU type of the resource. | string | "Intel" | No |
| topic_definitions | Map of topic names to their configurations. | map(object) | See below | No |
| sasl_users | Map of SASL usernames to their configurations. | map(object) | See below | No |
| sasl_acls | List of SASL ACL configurations. | list(object) | See below | No |

## Output Variables

| Name | Description |
|------|-------------|
| kafka_instance_id | ID of the created Kafka instance. |
| kafka_instance_name | Name of the created Kafka instance. |
| kafka_topic_names | List of created topic names. |
| sasl_plaintext_endpoint | SASL plaintext endpoint. |
| sasl_ssl_endpoint | SASL SSL endpoint. |
| sasl_user_ids | IDs of created SASL users. |

## Notes

- This example creates a Kafka instance with SASL authentication enabled.
- SASL users and ACLs provide fine-grained access control.
- The `type` for SASL users can be `plain` or `scram`.
