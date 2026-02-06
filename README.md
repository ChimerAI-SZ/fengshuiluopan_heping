# 24山风水堪舆罗盘 App

基于24山的专业风水方位测量工具，支持多原点多终点测量、扇形区域搜索、生活圈分析等功能。

## 📱 项目状态

- ✅ **V0 基础功能**：已完成
- 🔄 **V1 多点多案例**：规划中
- 🔄 **V2 扇形搜索**：规划中
- 🔄 **V3 生活圈功能**：规划中
- 🔄 **V4 新手指导**：规划中

## 🎯 V0 功能（已完成）

### 核心功能
- ✅ 地图抽象层与高德地图集成
- ✅ 罗盘 Canvas 绘制（24山刻度、八卦、方位标记）
- ✅ GPS 定位与传感器集成
- ✅ 单原点单终点功能
- ✅ 连线信息面板（方位角、24山、八卦、五行、距离）
- ✅ 数据层完整实现（Isar 数据库）
- ✅ 坐标转换（WGS-84 ↔ GCJ-02）

### 技术栈
- **前端框架**：Flutter 3.38.9
- **状态管理**：Riverpod 2.6.1
- **数据库**：Isar Community 3.3.0
- **地图 SDK**：高德地图 (AMap)
- **传感器**：flutter_compass 0.8.1

## 🚀 快速开始

### 环境要求
- Flutter SDK >= 3.10.8
- Dart SDK >= 3.10.8
- Android SDK >= 34
- JDK 17

### 安装步骤

1. **克隆项目**
   ```bash
   git clone <your-repo-url>
   cd luopan_app
   ```

2. **安装依赖**
   ```bash
   flutter pub get
   ```

3. **生成代码**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **运行应用**
   ```bash
   flutter run
   ```

## 📖 文档

- [开发计划](DEVELOPMENT_PLAN.md) - 完整的 Phase 开发计划
- [本地测试指南](LOCAL_TESTING_GUIDE.md) - 在本地电脑上测试 V0 功能
- [V0 测试清单](V0_TEST_CHECKLIST.md) - 详细的功能测试清单

## 🏗️ 项目结构

```
lib/
├── core/                      # 核心算法
│   ├── feng_shui_engine.dart  # 风水计算引擎
│   └── coordinate_converter.dart  # 坐标转换
├── data/                      # 数据层
│   ├── models/                # 数据模型
│   └── repositories/          # 数据仓库
├── features/                  # 功能模块
│   ├── map_view/              # 地图页面（Android/iOS）
│   └── map_view_linux/        # 地图页面（Web/Linux 演示版）
├── map/                       # 地图抽象层
│   ├── interfaces/            # 地图接口
│   ├── amap/                  # 高德地图适配器
│   └── models/                # 地图模型
└── shared/                    # 共享组件
    ├── constants/             # 常量
    └── utils/                 # 工具函数
```

## 🧪 测试

### 运行测试
```bash
flutter test
```

### 代码分析
```bash
flutter analyze
```

## 📝 开发规范

### Git 提交规范
```
feat: 新功能
fix: 修复 Bug
docs: 文档更新
style: 代码格式调整
refactor: 重构
test: 测试相关
chore: 构建/工具链相关
```

### 代码风格
- 遵循 Dart 官方代码风格
- 使用 `flutter_lints` 进行代码检查
- 所有公共 API 必须有文档注释

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

Copyright © 2026 Luopan App Team

---

**开发团队**：Heping + Claude Sonnet 4.5
**最后更新**：2026-02-06
