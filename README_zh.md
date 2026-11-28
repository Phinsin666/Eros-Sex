# Eros-Sex

**开源、纯本地隐私存储的 iOS 亲密生活日历（原生 SwiftUI）**

<p align="left">
  <a href="README.md">English</a> | <strong>简体中文</strong>
</p>

[![Build Unsigned IPA](https://github.com/Phinsin666/Eros-Sex/actions/workflows/build-ipa.yml/badge.svg)](https://github.com/Phinsin666/Eros-Sex/actions/workflows/build-ipa.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-E58C9D.svg)](LICENSE)
[![Platform: iOS 16+](https://img.shields.io/badge/iOS-16.0%2B-9D7CD8.svg)]()

**Eros-Sex** 是一款完全开源、纯原生 SwiftUI 编写的 iOS 亲密生活日历与健康记录应用（零第三方依赖，100% 本地沙盒存储，不联网、不收集任何隐私数据）。

## 核心功能

- **亲密日历视图**：暗夜微醺 + 莫兰迪玫瑰/星夜紫视觉风格；月历以双色圆点区分「伴侣亲密」与「独处时光」，顶部实时展示本月次数、平均时长、平均评分与高潮率。
- **双模式详尽记录**：
  - **伴侣亲密模式**：伴侣、日期与时长、地点、保护措施、多选体位/姿势、发起方、结束方式、氛围与道具、双方高潮次数、事后心情、5 星评分、甜蜜时刻文字备注与本地私密照片。
  - **独处时光模式**：支持记录独处活动、辅助内容/影片、道具与方式、高潮次数与心情评分。
  - **快捷记录模板**：一键套用常用预设，并支持将任意表单存为自定义模板。
- **呼吸光晕计时器**：实时计时，结束后一键带入开始时间与持续时长进入记录页。
- **数据洞察与统计（Swift Charts）**：按本周 / 本月 / 本年 / 全部查看频率趋势图、活跃时段分布、偏爱地点、偏爱体位、保护措施占比与伴侣维度统计。
- **隐私与安全**：
  - 支持 **Face ID / Touch ID + 4 位数字密码锁**。
  - 支持 **切后台自动模糊保护**（多任务卡片防窥）。
  - 支持 **低调伪装文案**（将敏感标题切换为「生活手账 / 达成率」）。
  - 支持 **JSON 一键导出备份与恢复**。

---

## 下载与自签安装

1. 前往本仓库的 [Releases 页面](https://github.com/Phinsin666/Eros-Sex/releases) 下载最新的 `Eros-Sex-unsigned.ipa`。
2. 使用任意 iOS 自签工具安装到 iPhone：
   - **TrollStore（巨魔） / AltStore / SideStore / Sideloadly / 爱思助手 / 轻松签** 均可直接签名安装。

## 自行编译

### 方式一：Fork 本仓库使用 GitHub Actions 云编译
Fork 后在仓库的 **Actions** 页面手动触发 **Build Unsigned IPA**，即可在约 1 分钟内获得未签名 `.ipa`。

### 方式二：本地 Mac 编译（需安装 Xcode 16+）
```bash
chmod +x build_ipa.sh
./build_ipa.sh
```
编译产物输出在 `dist/Eros-Sex-unsigned.ipa`。

## 隐私与免责声明

- 本应用不包含任何网络请求或第三方统计 SDK，所有记录与照片均仅保存在设备本地沙盒中。
- 请定期使用应用内「设置 → 导出 JSON 备份文件」做好数据备份，以防卸载或重签导致数据丢失。

## License

MIT License © 2026 [Phinsin666](https://github.com/Phinsin666)
