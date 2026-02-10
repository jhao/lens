# LENS（转见）Demo

LENS 是一个「5 分钟情绪急救 + 认知训练」的 Flutter Demo。它通过 HRV 触发、ABC 对话、透镜卡、微行动、HRV 效果展示与成长印记形成完整闭环，并以本地存储沉淀周/月报告。

## 环境要求
- Flutter 3.22+（Dart 3.3+）
- iOS/Android 模拟器或真机

## 运行步骤
```bash
flutter pub get
flutter run
```

## 关键设计说明
- **架构分层**：`presentation / domain / data` 清晰拆分，状态管理使用 Riverpod。
- **本地存储**：Hive 保存设置与会话，JSON 导出可直接复制到剪贴板。
- **Mock AI**：通过 `LLMService` 抽象 + `MockLLMService` 规则生成，保留未来接入真实 LLM 的接口。
- **HRV 触发**：首页 HRV 随机游走，超过阈值弹出 SOS。支持手动“异常飙升”。

## 目录结构
```
lib/
  app.dart
  core/
  data/
  domain/
  presentation/
assets/
```

## 关键页面与交互路径（截图位）
1. **Onboarding**：三张卡片介绍 + 昵称/语音/晨间仪式设置
2. **Home**：HRV 实时卡 + 异常飙升按钮 + 最近成长印记 + 快捷入口
3. **SOS 弹窗**：试试 / 回头 / 给我滚
4. **Chat**：5 分钟倒计时 + ABC 对话
5. **Lens Cards**：三张透镜卡横滑 + 不给面子刷新 + 分享
6. **Micro Actions**：三张行动卡 + 不给面子卡
7. **Result**：HRV 前后对比动画 + 成长值
8. **Growth Gallery**：成长印记列表/详情 + 分享（使用代码占位插画）
9. **Reports**：周/月报告指标 + 场景分布
10. **Settings**：昵称/语气/语音播报/导出 JSON/清空数据

## 未来扩展接口点
- **真实 LLM**：替换 `MockLLMService` 为真实服务（HTTP / SDK）。
- **可穿戴 HRV SDK**：将 `HrvSimulator` 换成 SDK 采集流。
- **系统通知**：将弹窗与定时器替换为系统通知通道。
