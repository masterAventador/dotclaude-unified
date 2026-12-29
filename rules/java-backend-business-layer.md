# Java 业务层

多模块项目的默认边界如下。单模块可用包实现同样的职责划分。

- `-api` 仅公开对内接口、DTO 和事件契约，不泄露持久化实体和实现。跨域查询调用公开接口，不直接依赖其他领域的 `-core`。
- `-core/web` 处理 HTTP 输入、校验和输出，`api` 实现对内接口。两者复用 `internal` 的服务、领域规则和仓储，事务放在业务操作边界。
- 事件由发布方定义，可用不可变 record 表达已发生的事实。监听器放在订阅方的 `event`。依赖事务提交结果的通知可用 `@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)`，根据可靠性要求处理失败、重试和幂等。
