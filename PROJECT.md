# HomeWorth: Net Worth Tracker

> 家庭资产习惯养成工具 iOS 版
>
> 状态：✅ 已提交审核 | 版本：V1.0 | 更新：2026-04-21

---

## 📋 基本信息

| 属性 | 内容 |
|------|------|
| **App 名称** | HomeWorth: Net Worth Tracker |
| **Bundle ID** | com.wealthkeeper |
| **Team** | G7RA2PAX7U |
| **当前版本** | 1.0（审核中） |
| **开发框架** | SwiftUI |
| **目标平台** | iOS 16+ |
| **发布市场** | App Store（全球） |
| **隐私政策** | https://xiaohao7023.github.io/wealthkeeper-privacy/ |

---

## 🎯 产品定位

**一句话定位：** Stop tracking every expense. Start seeing your net worth.

**核心差异化：** 不记流水账，每周 2 分钟管理资产

**目标用户：** 不想每天记流水账，但希望定期了解家庭净资产状况的用户

**核心特点：**
- 不记流水：只记录资产结构，不追踪每一笔消费
- 极简时间：每周 2 分钟完成资产更新
- 隐私优先：数据仅存储在本地设备，不上传云端
- 可视化：图表展示资产趋势与构成
- 财富体检：2 分钟快速评估财务健康度
- 习惯养成：每周本地通知提醒用户更新资产

---

## 💰 订阅设计

### 定价方案

| 周期 | 价格 | 年化 | 说明 |
|------|------|------|------|
| Monthly | $4.99/月 | ~$60/年 | 灵活选项 |
| **Yearly** | **$19.99/年** | — | **主推**，7天免费试用 |

### 商品配置

| 商品 | Product ID | 价格 | 试用期 |
|------|-----------|------|--------|
| Monthly | `com.wealthkeeper.premium.monthly` | $4.99 | 无 |
| Yearly | `com.wealthkeeper.premium.yearly` | $19.99 | 7天 Free Trial |

> ⚠️ Product ID 一旦创建（即使删除）永久不可复用。代码中使用 `com.wealthkeeper.premium.monthly` / `com.wealthkeeper.premium.yearly`。

### 订阅权益

| 功能 | 免费版 | 订阅版 |
|------|--------|--------|
| 资产记录（CRUD） | ✅ 无限 | ✅ 无限 |
| 趋势图表 | ✅ | ✅ |
| 资产体检 | ✅ | ✅ |
| 本地存储 | ✅ | ✅ |
| 定期提醒通知 | ✅ | ✅ |
| 趋势图详情（历史点查看） | ❌ | ✅ |
| 数据导出/导入 | ❌ | ✅ |
| iCloud 云同步（后续） | ❌ | ✅ |

### IAP 技术实现

- **StoreKit 2** + `Transaction.currentEntitlements`
- 订阅状态实时刷新（切回前台、前台活跃时）
- 沙盒测试：✅ 已验证购买流程

---

## 📱 App Store 上架信息

### 截图文案（6张）

| # | 场景 | 文案 |
|---|------|------|
| 1 | 首页总览 | Stop tracking every expense. |
| 2 | 财富全景 | See your true net worth. |
| 3 | 四大资产 | Cash, investment, home, debt. All in one place. |
| 4 | 趋势图表 | — |
| 5 | 欢迎页 | — |
| 6 | 订阅页 | — |

### 关键词

```
family wealth, asset tracker, net worth, personal finance,
wealth management, family finance, financial health
```
约 96 字符

### App Store 文案

**副标题：** Track Your Family Wealth, Build Real Net Worth

**一句话介绍：**
> Track your family assets — cash, investments, property, and debts — all in one place. Get weekly reminders to review your net worth and stay on top of your financial health.

---

## 🌐 多语言扩展计划

### 语言列表

| # | 语言 | 代码 | 状态 |
|---|------|------|:----:|
| 1 | English | `en` | ✅ 已有 |
| 2 | 简体中文 | `zh-Hans` | ✅ 已有 |
| 3 | 繁体中文 | `zh-Hant` | ⭐ 待实现 |
| 4 | 日语 | `ja` | ⭐ 待实现 |
| 5 | 德语 | `de` | ⭐ 待实现 |
| 6 | 西班牙语 | `es` | ⭐ 待实现 |
| 7 | 法语 | `fr` | ⭐ 待实现 |
| 8 | 韩语 | `ko` | ⭐ 待实现 |

### 货币支持

| 货币 | 代码 | 符号 | 状态 |
|------|------|------|:----:|
| US Dollar | USD | `$` | ✅ |
| Euro | EUR | `€` | ✅ |
| British Pound | GBP | `£` | ✅ |
| Japanese Yen | JPY | `¥` | ✅ |
| Korean Won | KRW | `₩` | ✅ |
| Chinese Yuan | CNY | `¥` | ✅ |
| New Taiwan Dollar | TWD | `NT$` | ⭐ 待实现 |
| Hong Kong Dollar | HKD | `HK$` | ⭐ 待实现 |

---

## 🗂️ 项目结构

```
jia-iOS/
├── PROJECT.md              # 本文档（唯一）
├── build-and-run.sh       # 构建脚本
├── icon.png               # App Icon 源文件
│
└── JiaAssetsApp/           # Xcode 项目
    ├── JiaAssetsApp.xcodeproj
    ├── JiaAssetsApp.swift  # App 入口
    ├── Models.swift        # 数据模型（Asset, TrendPoint, CheckupReport）
    ├── Store.swift         # AssetStore — 全局状态管理
    ├── DesignTokens.swift  # 颜色、样式 token
    │
    ├── Views/
    │   ├── ContentView.swift              # 首页
    │   ├── Charts.swift                   # 趋势图、环形图
    │   ├── Components.swift                # 通用组件
    │   ├── AddAssetModal.swift             # 添加资产
    │   ├── EditAssetModal.swift            # 编辑资产
    │   ├── SettingsView.swift             # 设置页
    │   ├── SupportSheetView.swift         # 订阅购买页
    │   ├── SubscriptionManagementView.swift # 管理订阅
    │   ├── SubscriptionTipView.swift      # 订阅提示条
    │   ├── CheckupFlowView.swift          # 资产体检流程
    │   ├── GuideIntroView.swift           # 新用户引导
    │   ├── CelebrateView.swift            # 首次添加庆祝
    │   ├── TrendPointModal.swift          # 趋势点详情
    │   ├── PrivacyPolicyView.swift        # 隐私政策
    │   ├── AboutView.swift                # 关于页
    │   └── TermsOfServiceView.swift       # 服务条款
    │
    ├── Assets.xcassets/       # 图标、颜色资源
    ├── Utils/
    │   ├── Localization.swift    # 本地化
    │   ├── CurrencyManager.swift # 货币管理
    │   ├── IAPManager.swift      # StoreKit 2 订阅管理
    │   └── NotificationManager.swift # 本地通知
    └── Resources/
        └── Localizations/       # en / zh-Hans 本地化文件
```

---

## 🧩 核心功能

### 资产类型

| 类型 | 标识 | 颜色 | 子类 |
|------|------|------|------|
| 现金流 | cash | #3A7BFF | 储蓄账户、定期存款、电子钱包、现金等 |
| 固定资产 | fixed | #667EEA | 自住房产、投资房产、车辆等 |
| 投资理财 | investment | #37C8A9 | 股票、基金、债券、银行理财、保险等 |
| 负债 | debt | #FF8A65 | 房贷、车贷、信用卡欠款等 |

### 数据存储

- **UserDefaults**：显示偏好、引导状态、订阅提示频率
- **Documents 目录**：JSON 文件（`jia-assets.json`、`jia-trend.json`）
- **备份格式**：JSON，支持导出/导入

---

## 🐛 Bug 修复记录（V1.0 审核前）

| # | 问题 | 修复文件 | 状态 |
|---|------|----------|------|
| 1 | purchaseSuccess alert 不重置，重复购买弹窗不出来 | SupportSheetView, CheckupFlowView | ✅ |
| 2 | `.constant()` 错误弹窗可能无限循环 | SupportSheetView, CheckupFlowView | ✅ |
| 3 | Restore 失败也显示"恢复成功" | SettingsView, CheckupFlowView | ✅ |
| 4 | isInTrial 永远为 true（超过7天仍显示试用） | IAPManager | ✅ |
| 5 | TermsOfService 品牌名 WealthKeeper → HomeWorth | TermsOfServiceView | ✅ |
| 6 | 每次打开 App 都弹订阅页（7天限制） | Store.swift | ✅ |
| 7 | isPremium 非 @Published，不实时刷新 | Store.swift | ✅ |
| 8 | 切回前台不刷新订阅状态 | ContentView | ✅ |
| 9 | 产品加载失败无重试机制 | SupportSheetView | ✅ |
| 10 | CheckupFlowView Restore 无反馈 | CheckupFlowView | ✅ |

---

## 📁 文件变更记录

本次整理后保留文档：

| 文件 | 说明 |
|------|------|
| `PROJECT.md` | 唯一项目文档（含历史、订阅、上架信息） |
| `build-and-run.sh` | 构建脚本 |
| `JiaAssetsApp/` | 完整 Xcode 项目 |

本次删除文档：

| 文件 | 原因 |
|------|------|
| `README.md` | 内容已合并到 PROJECT.md |
| `SUBSCRIPTION_DESIGN.md` | 内容已合并到 PROJECT.md |
| `APP_STORE_LISTING.md` | 内容已合并到 PROJECT.md |
| `LOCALIZATION_PLAN.md` | 内容已合并到 PROJECT.md |
| `出海产品认知_20260420.md` | 过时文档 |
| `Hermes_V3.2_Full.md` | Hermes Agent 系统文档，非项目文件 |

---

## 📝 更新日志

### V1.0（2026-04-21）— 当前审核版本

- ✅ 提交 App Store 审核
- ✅ 完成 10 项 IAP bug 修复
- ✅ 品牌名统一为 HomeWorth
- ✅ 演示数据真实化（2024年1月→2026年4月，28个数据点）
- ✅ App Icon 白色背景（去除 Alpha 通道）
- ✅ 订阅页每7天最多弹一次

### V1.6
- 订阅页优化（年卡金色样式、主推年卡）
- 引导页名称统一为 HomeWorth
- 备份文件扩展名统一为 .json
- 体检报告串联区块优化

### V1.5
- StoreKit 2 订阅内购接入
- 本地通知提醒
- 欢迎页全新设计

### V1.4
- 核心资产管理（CRUD）
- 趋势图、构成图
- 资产体检
- 数据备份导入导出

---

*文档更新时间：2026-04-21*
