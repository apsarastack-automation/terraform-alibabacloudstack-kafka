# 带 Topic 的 Kafka 实例

本示例用于创建一个新的 Kafka 实例及其 Topic。

## 使用方法

1. 通过 `terraform.tfvars` 或命令行配置变量：
   ```hcl
   instance_name = "my-kafka-instance"
   zone_id       = "cn-hangzhou-a"
   topic_definitions = {
     user_topic = {
       partition_num = 12
       remark        = "用户事件 Topic"
     }
     order_topic = {
       partition_num = 8
       remark        = "订单事件 Topic"
     }
   }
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

## 输入变量

| 名称 | 描述 | 类型 | 示例值 | 必需 |
|------|------|------|--------|------|
| instance_name | 要创建的新 Kafka 实例名称。 | string | "tfkafka1" | 是 |
| zone_id | 实例的可用区 ID。 | string | "cn-hangzhou-a" | 否 |
| spec | 实例规格。 | string | "Broker4C16G" | 否 |
| cpu_type | 资源的 CPU 类型。 | string | "Intel" | 否 |
| topic_definitions | Topic 名称到配置的映射。 | map(object) | 见下方示例 | 否 |

`topic_definitions` 示例：
```hcl
{
  topic1 = {
    partition_num = 12
    remark        = "应用事件 Topic"
  }
  topic2 = {
    partition_num = 6
    remark        = "日志 Topic"
  }
}
```

## 输出变量

| 名称 | 描述 |
|------|------|
| kafka_instance_id | 创建的 Kafka 实例 ID。 |
| kafka_instance_name | 创建的 Kafka 实例名称。 |
| kafka_topic_names | 创建的 Topic 名称列表。 |
| sasl_plaintext_endpoint | SASL 明文接入点。 |
| sasl_ssl_endpoint | SASL SSL 接入点。 |

## 注意事项

- 本示例创建新的 Kafka 实例和 Topic。
- Topic 创建后，分区数不能减少（只能增加）。
