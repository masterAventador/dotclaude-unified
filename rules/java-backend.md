# Java 后端

沿用项目的技术栈、模块边界和接口契约。新建项目或模块参考 [标准模板](../templates/java-backend.md)。改业务看 [业务层](java-backend-business-layer.md)，改公共能力看 [基础层](java-backend-foundation-layer.md)。

- 按实际复杂度拆分职责。纯工具方法可用 `static`，常量用 `static final`。Spring Bean、事务代理、接口实现和有状态对象保留实例与依赖注入。
- 保持现有客户端兼容。新接口按协议约定选择 HTTP 状态码和响应格式。仅在已有契约要求时统一返回 HTTP 200 并通过响应体表示业务结果。
- 按变更选择测试。业务逻辑可用 JUnit 和 Mockito，Web 层用 `@WebMvcTest`，JPA 查询用 `@DataJpaTest`，装配和集成行为用 `@SpringBootTest`。重复构造复杂对象时提取 `TestFixtures`。
- 快速测试可用 H2。涉及数据库方言、索引或事务语义时，用生产同类数据库验证，可使用 Testcontainers。
