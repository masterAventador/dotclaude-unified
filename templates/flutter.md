# Flutter 多模块项目参考

适合有多个业务入口的 App，默认用 GetX。单功能工具可以先在一个包内分目录，出现共享需求再拆。

```text
lib/main.dart                         初始化存储、依赖和路由，组装各入口
business_packages/<proj>_<feature>/
  lib/<proj>_<feature>.dart           导出首页和对外路由
  lib/<proj>_<feature>_routes.dart    需要对外导航时提供 routes()
  lib/src/<page>/                     xxx_page.dart、按需配套的 xxx_controller.dart
  lib/src/api/                        聚合入口、req/ 和 models/
  test/                               *_test.dart
foundation_packages/<proj>_<role>/    共用包按需建立
```

按 Tab 或独立功能（如登录）划分业务包。包名前缀统一，使用 `pubspec.yaml` 声明依赖。若项目已有测试聚合入口，新增用例一并接入。

## GetX 导航示例

```dart
// 模块内直接传参
Get.to(() => OrderPage(orderId: id));

// 跨模块引用公共路由名，在目标模块的路由入口校验和转换参数
Get.toNamed(AppRoutes.order, arguments: id);
```

使用 GetStorage 时在读取前完成所用容器的初始化，按模块集中管理键名。
