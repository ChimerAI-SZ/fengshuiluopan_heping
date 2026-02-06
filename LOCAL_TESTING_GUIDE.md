# 本地测试指南

## 📱 在本地电脑上测试 V0 功能

### 步骤 1：从服务器复制项目到本地

**方法 A：使用 scp（推荐）**

```bash
# 在本地电脑上运行
scp -r heping@183.240.204.56:/home/heping/luopan_app ~/luopan_app
```

**方法 B：使用 Git（如果已推送到 GitHub）**

```bash
git clone <your-repo-url> ~/luopan_app
```

---

### 步骤 2：安装 Flutter（如果本地没有）

**macOS**:
```bash
# 下载 Flutter SDK
cd ~
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"

# 运行 flutter doctor
flutter doctor
```

**Windows**:
1. 下载 Flutter SDK: https://docs.flutter.dev/get-started/install/windows
2. 解压到 `C:\src\flutter`
3. 添加到 PATH: `C:\src\flutter\bin`

**Linux**:
```bash
cd ~
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"
flutter doctor
```

---

### 步骤 3：安装依赖

```bash
cd ~/luopan_app
flutter pub get
```

---

### 步骤 4：连接 Android 设备

**方法 A：使用真机（推荐，可测试 GPS 和罗盘）**

1. 手机开启开发者模式：
   - 进入"设置" → "关于手机"
   - 连续点击"版本号" 7 次

2. 开启 USB 调试：
   - 返回"设置" → "开发者选项"
   - 开启"USB 调试"

3. USB 连接电脑，手机授权

4. 验证连接：
   ```bash
   flutter devices
   ```

**方法 B：使用模拟器**

```bash
# 启动模拟器
flutter emulators --launch <emulator_id>

# 或使用 Android Studio 启动模拟器
```

---

### 步骤 5：运行 App

```bash
cd ~/luopan_app
flutter run
```

**或者指定设备**：
```bash
flutter run -d <device_id>
```

---

## 🧪 V0 功能测试清单

### 1. 权限申请
- [ ] 启动 App，弹出定位权限申请
- [ ] 点击"允许"授予权限

### 2. 地图功能
- [ ] 地图正确加载（显示当前位置附近）
- [ ] 地图可以手势拖动
- [ ] 地图可以双指缩放
- [ ] 点击卫星图标，切换到卫星地图
- [ ] 点击 +/- 按钮，缩放地图

### 3. 罗盘功能（真机测试）
- [ ] 屏幕中心显示 24 山罗盘
- [ ] 罗盘包含：外圈方位、八卦层、24 山层、中心指针
- [ ] 转动手机，罗盘跟随旋转
- [ ] 红色指针始终指向地理北方

### 4. 十字准星
- [ ] 屏幕正中心显示红色十字准星
- [ ] 拖动地图时，准星位置不变（固定在屏幕中心）

### 5. 加点功能
**添加原点**：
- [ ] 点击 "📍" 按钮
- [ ] 输入名称："原点1"
- [ ] 选择"原点"
- [ ] 点击"确定"
- [ ] 地图移动到原点位置
- [ ] 原点位置显示 Marker

**添加终点**：
- [ ] 拖动地图到另一个位置
- [ ] 点击 "📍" 按钮
- [ ] 输入名称："终点1"
- [ ] 选择"终点"（应该默认选中）
- [ ] 点击"确定"
- [ ] 自动绘制红色连线
- [ ] 地图自动 Fit Bounds（原点和终点同时可见）

### 6. 连线信息面板
- [ ] 点击红色连线
- [ ] 底部弹出信息面板
- [ ] 显示：方位角、方向、二十四山、八卦、五行、距离
- [ ] 点击面板右上角 "✕" 按钮，面板消失

### 7. V0 限制测试
- [ ] 尝试添加第二个原点，提示"V0 版本只支持单原点"
- [ ] 尝试添加第二个终点，提示"V0 版本只支持单终点"

---

## 🐛 常见问题

### 问题 1：`flutter: command not found`
**解决**：确保 Flutter 已添加到 PATH
```bash
export PATH="$PATH:/path/to/flutter/bin"
```

### 问题 2：`No devices found`
**解决**：
- 检查手机是否连接
- 运行 `adb devices` 查看设备
- 确保 USB 调试已开启

### 问题 3：高德地图不显示
**解决**：
- 检查网络连接
- 确保已授予定位权限
- 查看 Android Logcat 日志

### 问题 4：罗盘不旋转
**解决**：
- 确保使用真机测试（模拟器无传感器）
- 检查是否授予传感器权限

### 问题 5：编译错误 `*.g.dart not found`
**解决**：运行代码生成
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 📊 测试结果记录

测试完成后，请记录：

| 功能 | 状态 | 备注 |
|------|------|------|
| 权限申请 | ✅/❌ | |
| 地图加载 | ✅/❌ | |
| 罗盘显示 | ✅/❌ | |
| 罗盘旋转 | ✅/❌ | |
| 加点功能 | ✅/❌ | |
| 连线绘制 | ✅/❌ | |
| 信息面板 | ✅/❌ | |
| 坐标精度 | ✅/❌ | 偏差: ___ 米 |

---

## 🚀 测试完成后

如果 V0 功能测试通过，可以：
1. 反馈测试结果
2. 开始 Phase 3 (V1 多点多案例) 开发
3. 或者修复发现的 Bug

---

**测试日期**：________
**测试设备**：________
**Android 版本**：________
**测试人员**：________
