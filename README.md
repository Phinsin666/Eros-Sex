# Aphrodite — 你的私密亲密日历 (iOS Native SwiftUI)

一款纯原生 SwiftUI 打造的私密亲密生活日历与健康记录应用（iOS 16+，零第三方依赖），所有数据 100% 本地沙盒存储。

## 核心功能

- **亲密日历视图**：月历网格展示伴侣亲密（玫瑰色）与独处时光（星夜紫）圆点标记，月度统计摘要条，点选日期查看当日详细记录。
- **双模式详尽记录**：
  - **伴侣亲密模式**：伴侣、时间与时长、地点、保护措施、体位/姿势（多选）、发起方、结束方式、氛围与道具、双方高潮次数、事后心情、5 星评分、甜蜜时刻文字备注与本地私密照片。
  - **独处时光模式**：支持记录自慰活动、辅助内容/影片、道具与方式、高潮次数与心情评分。
  - **快捷记录模板**：一键套用常用预设，支持将当前表单存为自定义模板。
- **呼吸光晕计时器**：实时计时，结束后一键带入开始时间与持续时长进入记录表单。
- **数据洞察与统计（Swift Charts）**：按本周 / 本月 / 本年 / 全部查看频率趋势图、活跃时段分布、偏爱地点、偏爱体位、保护措施占比与伴侣维度统计。
- **隐私与安全**：
  - 支持 **Face ID / Touch ID + 4 位数字密码锁**。
  - 支持 **切后台自动模糊遮罩**（多任务界面防窥）。
  - 支持 **低调伪装文案**（将界面标题切换为「生活手账 / 达成率」）。
  - 支持 **JSON 一键导出备份与恢复**。

---

## 获取未签名 `.ipa` 并自签安装到 iPhone

### 方式一：GitHub Actions 云端免费自动编译（无需本地安装 Xcode）

1. 在 GitHub 上创建一个**私有仓库（Private Repository）**，例如 `AphroditeCalendar`。
2. 在本目录执行以下命令推送代码：
   ```bash
   git init
   git add .
   git commit -m "Initial commit: Aphrodite iOS app"
   git branch -M main
   git remote add origin https://github.com/<你的用户名>/AphroditeCalendar.git
   git push -u origin main
   ```
3. 打开 GitHub 仓库的 **Actions** 页面，等待 **Build Unsigned IPA** 工作流运行完成（约 2~3 分钟）。
4. 点进运行记录，在底部的 **Artifacts** 区域下载 `Aphrodite-unsigned-ipa`，解压得到 `Aphrodite-unsigned.ipa`。
5. 使用你常用的自签工具安装到 iPhone：
   - **AltStore / SideStore / Sideloadly / 爱思助手 / 轻松签 / 巨魔（TrollStore）** 均可直接签名安装。

### 方式二：本地 Mac 编译（需已安装 Xcode）

```bash
chmod +x build_ipa.sh
./build_ipa.sh
```
编译完成后在 `dist/Aphrodite-unsigned.ipa` 获取安装包。
