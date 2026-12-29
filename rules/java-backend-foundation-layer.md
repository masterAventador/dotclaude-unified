# Java 基础层

公共能力按需提取为 `<proj>-common-<role>`。避免循环依赖，不引用业务模块和领域实体。

- `error`、`web` 统一异常映射和响应契约。采用 `BusinessException` 和 `ErrCode` 时，按领域管理错误码并检查冲突。沿用 `BaseResp<T>` 时保留 `success/code/message/data`，成功码为 0。
- `auth` 管理认证和当前用户上下文，请求结束时清理。`cache` 集中处理缓存键和过期策略。`storage` 用统一接口隔离云厂商 SDK。
- `ws` 管理连接、会话和推送。`util` 只收通用工具。`test` 共享集成测试配置和辅助方法，仅用于测试作用域。
