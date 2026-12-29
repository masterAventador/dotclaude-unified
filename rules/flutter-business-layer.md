# Flutter 业务层

以下为 GetX 多模块项目的默认做法。

- 页面负责展示和交互，业务状态、异步请求与流程编排交给 Controller。纯展示页可省略 Controller。避免在 `build` 中重复注册，及时释放本页持有的资源。
- 模块内用构造函数传参。跨模块通过公共路由名导航，在入口解析参数。业务包不互相引用，共享能力放基础层。
- 通过模块 API 复用统一网络层，集中转换数据。每个接口的 `XxxReq` 和专用 `XxxData` 放在 `api/req/*_req.dart`，跨接口复用的领域模型放在 `api/models/`。
- 采用 `BaseReq` / `BaseResp<T>` 时，用 `parameters` 提交参数，按 `success` 和数据可空性处理结果。
