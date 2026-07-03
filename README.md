# Vitamin Tracker

一款简洁易用的 iOS 维生素/补剂服用记录与提醒 App。

## 项目概览

Vitamin Tracker 帮助用户追踪每日维生素和补剂服用情况，提供打卡记录、日历回顾、统计分析和本地提醒功能。

**技术栈：** SwiftUI + SwiftData + UserNotifications + MVVM

**最低系统：** iOS 17.0

**设计风格：** 简洁清爽，绿色健康主题，适配浅色/深色模式

---

## 项目结构

```
VitaminTracker/
├── VitaminTrackerApp.swift          # App 入口
├── project.yml                      # XcodeGen 项目配置
│
├── Models/
│   ├── Enums.swift                  # 枚举：分类、服用时间、状态
│   ├── Supplement.swift             # 补剂数据模型 + ReminderTime
│   └── IntakeRecord.swift           # 服用记录模型
│
├── Extensions/
│   └── Date+Extensions.swift        # Date 工具扩展
│
├── Services/
│   ├── NotificationManager.swift    # 本地通知管理
│   └── StatisticsCalculator.swift   # 统计计算逻辑
│
├── ViewModels/
│   ├── SupplementViewModel.swift    # 补剂 CRUD
│   ├── TodayViewModel.swift         # 今日页面数据
│   ├── CalendarViewModel.swift      # 日历页面数据
│   └── StatisticsViewModel.swift    # 统计页面数据
│
├── Views/
│   ├── ContentView.swift            # TabView 容器
│   ├── Today/
│   │   ├── TodayView.swift          # 今日打卡首页
│   │   └── SupplementRowView.swift  # 补剂行卡片
│   ├── Calendar/
│   │   ├── CalendarView.swift       # 月历视图
│   │   └── DayDetailView.swift      # 日期详情
│   ├── Stats/
│   │   └── StatisticsView.swift     # 统计页
│   ├── Settings/
│   │   └── SettingsView.swift       # 设置页（含免责声明）
│   ├── Supplement/
│   │   └── AddEditSupplementView.swift # 添加/编辑补剂表单
│   └── Components/
│       ├── ProgressRing.swift       # 环形/线性进度条
│       ├── StatCard.swift           # 统计卡片
│       └── CalendarDayCell.swift    # 日历日期格
│
└── Assets.xcassets/
    ├── Contents.json
    └── AccentColor.colorset/
        └── Contents.json            # 绿色主题色（浅色/深色适配）
```

---

## 功能模块

### 1. 补剂管理 (P0)
- 添加、编辑、删除补剂
- 字段：名称、分类、剂量、每日次数、推荐时间、备注
- 支持启用/禁用提醒及多时间提醒
- SwiftData 本地持久化

### 2. 每日打卡 (P0)
- 首页展示今日需服用的全部补剂
- 卡片式布局，显示名称/剂量/进度
- 一键服用 + 撤销操作
- 圆形进度环显示整体完成度
- 空状态引导用户添加

### 3. 日历回顾 (P1)
- 月视图日历网格
- 颜色标识每日状态（绿/橙/红/灰）
- 点击查看当天各补剂详情
- 图例说明

### 4. 统计分析 (P0/P1)
- 今日/7天/30天完成率
- 当前连续天 & 最长连续天数
- 本月概览摘要
- 各补剂完成率排行榜

### 5. 本地提醒 (P0)
- UNUserNotificationCenter 本地通知
- 每种补剂可设多个提醒时间
- 每日重复触发
- 前台后台均可显示
- 通知权限管理入口

### 6. 设置页
- 通知权限状态显示
- 清空所有数据
- 医疗免责声明
- 隐私说明

---

## 数据模型

### Supplement（补剂）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | UUID | 主键 |
| name | String | 名称 |
| categoryRaw | String | 分类枚举值 |
| dosage | String | 剂量文本 |
| dailyTargetCount | Int | 每日目标次数 |
| suggestedTimeRaw | String | 推荐服用时间枚举值 |
| notes | String | 备注 |
| reminderEnabled | Bool | 是否启用提醒 |
| reminderTimes | [ReminderTime] | 提醒时间列表 (1:N) |
| createdAt | Date | 创建时间 |
| updatedAt | Date | 更新时间 |
| isActive | Bool | 是否活跃 |

### ReminderTime（提醒时间）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | UUID | 主键 |
| hour | Int | 小时 (0-23) |
| minute | Int | 分钟 (0-59) |
| supplement | Supplement? | 所属补剂 |

### IntakeRecord（服用记录）
| 字段 | 类型 | 说明 |
|------|------|------|
| id | UUID | 主键 |
| supplement | Supplement? | 关联补剂 |
| timestamp | Date | 服用时间戳 |
| normalizedDate | Date | 标准化日期 (00:00:00) |

统计指标（完成率、连续天数、各补剂完成率等）由 `StatisticsCalculator` 根据已有数据动态计算，不持久化。

---

## 快速开始

### 方式一：使用 XcodeGen（推荐）

```bash
# 1. 安装 XcodeGen
brew install xcodegen

# 2. 生成 Xcode 项目
cd VitaminTracker
xcodegen generate

# 3. 打开项目
open VitaminTracker.xcodeproj

# 4. 在 Xcode 中选择 iOS 17.0+ 模拟器，按 Cmd+R 运行
```

### 方式二：手动创建 Xcode 项目

1. 打开 Xcode → File → New → Project
2. 选择 iOS → App，点击 Next
3. Product Name: `VitaminTracker`
4. Interface: SwiftUI
5. Language: Swift
6. Minimum Deployment: iOS 17.0
7. 保存到任意位置
8. 将本仓库 `VitaminTracker/` 目录下所有 `.swift` 文件拖入 Xcode 项目
9. 将 `Assets.xcassets` 替换 Xcode 生成的默认版本
10. 在 Target → Info 中添加 `NSCalendarsUsageDescription`
11. 在 Target → Signing & Capabilities 中配置 Team

### 运行要求

- Xcode 15.0+
- iOS 17.0+ (SwiftData 最低要求)
- Swift 5.9+

---

## 关键设计决策

### 为什么选择 SwiftData？
- iOS 17+ 原生框架，与 SwiftUI 深度集成
- `@Model` 宏大幅减少样板代码
- 自动 iCloud 支持（P2 扩展）
- `@Query` / `Predicate` 类型安全的查询

### 为什么每个 IntakeRecord 是一条记录（而不是每日汇总）？
- 记录每次服用的精确时间，粒度更细
- 便于未来扩展（如按小时统计、服药时间分析）
- 支持一天多次服用同一补剂

### 架构选择：MVVM
- **Model**: SwiftData `@Model` 类
- **ViewModel**: `@Observable` 类，负责业务逻辑
- **View**: SwiftUI 视图，通过 `@Environment(\.modelContext)` 获取数据
- **Service**: `NotificationManager`（单例）、`StatisticsCalculator`（静态方法）

---

## 医疗免责声明

本 App 仅用于个人服用记录和提醒，不构成医疗建议。关于维生素、补剂或药物使用，请咨询医生或专业医疗人员。

---

## License

MIT
