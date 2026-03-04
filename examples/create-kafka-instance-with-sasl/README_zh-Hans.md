# 带 SASL 认证的 Kafka 实例

本示例用于创建一个启用 SASL 认证的 Kafka 实例，包括 Topic、SASL 用户和 ACL。

## 使用方法

1. 通过 `terraform.tfvars` 或命令行配置变量：
   ```hcl
   instance_name = "my-secure-kafka"
   zone_id       = "cn-hangzhou-a"
   topic_definitions = {
     secure_topic = {
       partition_num = 8
       remark        = "SASL 安全 Topic"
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
2. 执行以下命令：
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

3. 清理资源：
   ```bash
   terraform destroy
   ```

## 要求

| 名称 | 版本 |
|------|------|
| terraform | >= 1.5.6 |

## 提供商

| 名称 | 版本 |
|------|------|
| alibabacloudstack | >= 3.18.24, < 3.19.0 |

## 模块

| 名称 | 来源 | 版本 |
|------|------|------|
| kafka_instance | ../../modules/kafka_instance | n/a |

## 管理的资源

| 名称 | 类型 |
|------|------|
| Kafka 实例 | alibabacloudstack_alikafka_instance |
| Kafka Topic | alibabacloudstack_alikafka_topic |
| Kafka SASL 用户 | alibabacloudstack_alikafka_sasl_user |
| Kafka SASL ACL | alibabacloudstack_alikafka_sasl_acl |

## 输入变量

| 名称 | 描述 | 类型 | 示例值 | 必需 |
|------|------|------|--------|------|
| instance_name | 要创建的新 Kafka 实例名称。 | string | "tfkafka-sasl" | 是 |
| zone_id | 实例的可用区 ID。 | string | "cn-hangzhou-a" | 否 |
| spec | 实例规格。 | string | "Broker4C16G" | 否 |
| cpu_type | 资源的 CPU 类型。 | string | "Intel" | 否 |
| topic_definitions | Topic 名称到配置的映射。 | map(object) | 见示例 | 否 |
| sasl_users | SASL 用户名到配置的映射。 | map(object) | 见示例 | 否 |
| sasl_acls | SASL ACL 配置列表。 | list(object) | 见示例 | 否 |

## 输出变量

| 名称 | 描述 |
|------|------|
| kafka_instance_id | 创建的 Kafka 实例 ID。 |
| kafka_instance_name | 创建的 Kafka 实例名称。 |
| kafka_topic_names | 创建的 Topic 名称列表。 |
| sasl_plaintext_endpoint | SASL 明文接入点。 |
| sasl_ssl_endpoint | SASL SSL 接入点。 |
| sasl_user_ids | 创建的 SASL 用户 ID。 |

## 注意事项

- 本示例创建启用 SASL 认证的 Kafka 实例。
- SASL 用户和 ACL 提供细粒度的访问控制。
- SASL 用户的 `type` 可以是 `plain` 或 `scram`。
