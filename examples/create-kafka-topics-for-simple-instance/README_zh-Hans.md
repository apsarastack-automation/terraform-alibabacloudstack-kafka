# 阿里云消息队列 Kafka（AliKafka）单实例环境创建Topic

该主模块用于在阿里云 Stack 上**管理已有 Kafka 实例**（通过实例 ID 引用），并为其**批量创建 Topic**。它不创建新 Kafka 实例，而是复用已存在的 `cluster-private-paas-default` 实例，专注于 Topic 生命周期管理。

## 功能特性

- ✅ **复用指定 Kafka 实例**：固定使用 ID 为 `cluster-private-paas-default` 的现有 AliKafka 实例  
- ✅ **批量创建/更新/销毁 Topic**：根据 `topic_definitions` 变量动态管理 Topic 配置（分区数、备注）  
- ✅ **输出关键连接信息**：提供 SASL 明文与 SSL 接入点，便于下游应用集成  
- ✅ **零配置开箱即用**：默认参数合理，无需额外网络或规格配置  

> ⚠️ **注意**：本模块**不支持**创建新 Kafka 实例、配置 SASL 用户/ACL、设置 VPC 或调整实例规格。如需这些能力，请直接使用子模块 `../../modules/kafka_instance`。

## 使用方法

### 基础用法：为默认实例创建 Topic

```hcl
module "kafka" {
  source = "<Module Path>"  # 替换为本主模块的实际路径

  topic_definitions = {
    "user-events" = {
      partition_num = 12
      remark        = "用户行为事件流"
    }
    "order-logs" = {
      partition_num = 6
      remark        = "订单处理日志"
    }
  }
}
```

### 进阶用法：仅指定部分参数（其余使用默认值）

```hcl
module "kafka" {
  source = "<Module Path>"

  topic_definitions = {
    "metrics" = {
      partition_num = 3  # 显式指定分区数
      # remark 使用默认空字符串
    }
  }
}
```

## 环境依赖

### Terraform Core

| 名称 | 版本 |
|------|------|
| Terraform | >= 1.5.6 |

### Provider

| 名称 | 版本 |
|------|------|
| alibabacloudstack | >= 3.18.24, < 3.19.0 |

## 模块变量

### 输入变量

| 名称 | 描述 | 类型 | 默认值 | 必需 |
|------|------|------|--------|------|
| `topic_definitions` | Topic 名称到配置的映射。每个 Topic 支持 `partition_num`（分区数，默认 `1`）和 `remark`（备注，默认空字符串） | `map(object({ partition_num = optional(number, 1), remark = optional(string, "") }))` | `{}` | 否 |

### 输出变量

| 名称 | 描述 |
|------|------|
| `kafka_instance_id` | Kafka 实例 ID（固定为 `cluster-private-paas-default`） |
| `kafka_instance_name` | Kafka 实例名称（从阿里云资源中读取） |
| `kafka_topic_names` | 当前创建/管理的所有 Topic 名称列表 |
| `sasl_plaintext_endpoint` | 实例的 SASL 明文接入点地址 |
| `sasl_ssl_endpoint` | 实例的 SASL SSL 接入点地址 |

## 示例

更多使用场景请参见 [`examples/`](./examples) 目录（如有）：
- `create-topics-for-default-cluster` —— 为默认集群创建多个 Topic
- `update-topic-partitions` —— 修改已有 Topic 的分区数量

## 注意事项

- 本模块**严格绑定至 ID 为 `cluster-private-paas-default` 的 Kafka 实例**，不接受自定义实例 ID 或创建新实例。
- Topic 的 `partition_num` 支持更新（扩容），但阿里云平台限制**分区数不可减少**，请谨慎设置初始值。
- `remark` 字段仅用于描述，不影响运行时行为。
- 所有输出值均来自底层子模块，确保底层 `../../modules/kafka_instance` 模块已正确实现数据源查询逻辑。
- 若 `topic_definitions` 为空（默认值 `{}`），则不创建任何 Topic，输出 `kafka_topic_names` 为空列表。