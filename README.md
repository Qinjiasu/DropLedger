# DropLedger

空投成本账本：记下每个项目的 Gas 与领到的奖励，算清楚到底回本没有。零后端、零账号、零追踪的 iOS 17+ SwiftUI 工具。

| | |
|---|---|
| Bundle ID | `com.qgg.dropledger` |
| 显示名称 | DropLedger |
| 最低系统 | iOS 17.0 |
| Swift | 6.0（Xcode 16 / macos-15 runner） |
| 工程生成 | XcodeGen（`project.yml`） |
| 内购 | `com.qgg.dropledger.pro.lifetime` · $0.99 一次买断（NonConsumable） |
| 免费额度 | 2 个项目 / 3 个钱包 |
| 支持邮箱 | gegesuiyuan@gmail.com |
| 常驻入口 | `https://x.com/Qgg1688` |

## 构建状态

- GitHub Actions：`macos-15` 上 Xcode 16.4 的 Release 构建已通过（checkout → xcodebuild -version → brew install xcodegen → xcodegen generate → xcodebuild build），见 [Actions](https://github.com/Qinjiasu/DropLedger/actions)。
- GitHub Pages：<https://qinjiasu.github.io/DropLedger/>（首页）、[隐私政策](https://qinjiasu.github.io/DropLedger/privacy-policy.html)、[技术支持](https://qinjiasu.github.io/DropLedger/support.html)。

## 快速开始

```bash
brew install xcodegen
cd DropLedger
xcodegen generate
open DropLedger.xcodeproj
```

在 **Signing & Capabilities** 里选 Team，插上 iPhone 就能跑。模拟器里也能用本地 StoreKit 配置走通买断流程。

## 功能

- **账本总览**：净收益、投入 Gas / Fee、已领奖励、ROI，一屏看完；下面一条回本进度（Pro）。
- **项目卡**：状态（进行中 / 已发币 / 归档）、链标签、三行数字、ROI 徽标、到期打卡胶囊。
- **项目详情**：按状态切换、流水列表（左滑删除）、打卡任务（点一下打卡、左滑删除）、编辑与删除项目。
- **记流水**：Gas / 成本或领取奖励，金额统一 USD，可选钱包、日期、备注；最多两位小数。
- **打卡任务**：每日 / 每周 / 一次性，到期自动亮起，连续次数按窗口是否接得上累计。
- **钱包花名册**：标签 + 公开地址 + 分组（主力 / 小号 / 测试），每个钱包的投入、回收率与关联项目；**不连接钱包、不需要私钥**。
- **CSV 导出（Pro）**：带 BOM 的 UTF-8，`UIActivityViewController` 交给系统分享面板。
- **内购**：StoreKit 2，`Transaction.updates` 监听、恢复购买、本地 `DropLedger.storekit` 配置。
- **隐私**：没有网络请求、没有分析 SDK、没有账号；数据只写在本机 `UserDefaults`。

## 工程结构

```
DropLedger/
├─ project.yml                      # XcodeGen 工程定义
├─ Resources/
│  ├─ Info.plist
│  ├─ DropLedger.storekit           # 本地内购配置（$0.99 终身，无订阅组）
│  ├─ AppIcon-1024.png              # 1024×1024 RGB，无 alpha
│  └─ Assets.xcassets/              # AppIcon + AccentColor（墨绿）
├─ Sources/
│  ├─ DropLedgerApp.swift
│  ├─ Models/                       # AirdropProject / LedgerEntry / CheckInTask / TrackedWallet / StarterLedger / 汇总与筛选
│  ├─ Services/                     # LedgerStore / StoreManager / CSVExporter
│  ├─ Support/                      # Theme / Color+Hex / Money·Date·Address 格式化
│  └─ Views/                        # ContentView / Ledger / Wallets / Pro / Settings / Common
├─ docs/                            # GitHub Pages：index / privacy-policy / support
├─ .github/workflows/build.yml      # macos-15 云端编译（3 行）
└─ APP_STORE_GUIDE.md
```

## 示例账本

首次启动会写入 5 个示例项目（TapeOut · X Layer、Polymarket · Polygon、Monad 测试网、Perp City · Base、Zora · Base）、4 个钱包、13 笔流水与 5 个打卡任务，数字与 Mini-App 预览完全一致：投入 $113.10、已领 $276.60、净收益 +$163.50。设置里可随时「恢复示例数据」或「清空全部账本」。

## 图标

`Resources/AppIcon-1024.png` 是按账本封面设计的：墨绿皮面 + 金色双线框 + 衬线 `DL` 字母。1024×1024、RGB、无 alpha、无圆角（iOS 自己裁）。

如果想换成 TapeCode #4298（青铜玉佩）那张传奇图，把原图居中裁成 1:1、缩到 1024×1024、转成无 alpha 的 RGB PNG，覆盖上面两个路径即可；上架前记得确认该图的使用授权。

## 上架前要做的三件事

1. 在 App Store Connect 建 App（Bundle ID `com.qgg.dropledger`），新建非消耗型内购 `com.qgg.dropledger.pro.lifetime`，价格 $0.99，开启家人共享。
2. 把 `https://qinjiasu.github.io/DropLedger/privacy-policy.html` 与 `https://qinjiasu.github.io/DropLedger/support.html` 填进隐私政策网址与技术支持网址（仓库 Settings → Pages，Source 选 `main` 的 `/docs`）。
3. 用开发者账号签名后 Archive 上传，先走 TestFlight 自查，再提交审核（审核备注见 `APP_STORE_GUIDE.md`）。

GitHub Actions 每次 push 都会在 `macos-15` 上跑一次 Release 构建，先证明工程能编译，再谈打包。
