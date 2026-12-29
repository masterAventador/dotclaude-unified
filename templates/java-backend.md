# Java 后端项目参考

常规业务服务默认 Java 21、Spring Boot 3.x、Maven、MySQL，按需使用 Redis。沿用项目兼容版本。小型服务从单模块按职责分包起步。

## 多领域项目

```text
pom.xml                                聚合、依赖及插件管理
bootstrap/                             启动与装配
business_packages/<proj>-<domain>-api/  对内接口、dto/、event/
business_packages/<proj>-<domain>-core/ web/、api/、internal/、event/
foundation_packages/<proj>-common-*/    通用能力，按需创建
```

以领域而非客户端页面划分模块。包根可用 `com.<proj>.<domain>`。跨领域只依赖对方公开契约，可用 Maven Enforcer 和 ArchUnit 防止越界引用。

## 以用户模块为例

```java
// user-api 对其他领域公开
public interface UserApi {
    UserDto findById(long id);
}
```

`user-core` 中的 `UserApiImpl` 与 `UserController` 共用查询服务。注册成功后可发布 `UserRegisteredEvent`，通知模块自行订阅。

使用 Maven 时可用 Surefire 跑 `*Test`，Failsafe 在 `verify` 跑 `*IT`。确认插件已配置且目标用例实际执行。
