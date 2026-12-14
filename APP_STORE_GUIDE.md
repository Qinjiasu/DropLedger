# DropLedger App Store 上架全套指引

> Bundle ID：`com.qgg.dropledger` ｜ 内购：`com.qgg.dropledger.pro.lifetime`（$0.99 NonConsumable） ｜ 支持邮箱：gegesuiyuan@gmail.com ｜ X：[@Qgg1688](https://x.com/Qgg1688)

---

## 一、商店元数据（可直接复制）

- **App 名称**：DropLedger
- **英文名称**：DropLedger: Airdrop Cost Ledger
- **副标题（30 字符内含空格）**：空投成本账本，算清回本没有
- **主要类别**：财务（Finance）
- **次要类别**：工具（Utilities）
- **主语言**：简体中文（建议再加英语本地化）
- **年龄分级**：4+（无任何受限内容；不涉及真实交易、不含投资建议）
- **关键词（≤100 字符）**：
  `空投,撸毛,成本账本,gas,记账,收益,ROI,回本,钱包,加密,airdrop`
- **英文关键词**：
  `airdrop,ledger,gas,cost,pnl,tracker,roi,wallet,crypto,portfolio`

### 宣传文本（Promotional Text，170 字符内）

```text
撸毛最怕算不清账：Gas 花了多少、空投值多少、到底回本没有。
DropLedger 把这些记在一本账里，净收益、ROI 与回本进度实时算好——不连接钱包，也不要私钥。
```

### 描述（Description）

```text
DropLedger 是一本空投成本账本：把每个项目的 Gas 与领到的奖励记下来，随时知道自己是赚还是亏。

【为什么需要】
撸毛的账散在浏览器历史、交易记录和截图里。真正要紧的三个数字——花了多少、拿回多少、还差多少才回本——从来没人替你算。
DropLedger 只做一件事：把这些数字算清楚。

【功能】
1. 项目账本：一个项目一本小账，记录 Gas / 手续费与领取奖励，金额统一 USD。
2. 实时结算：总投入、已领奖励、净收益、ROI，随每一笔流水更新。
3. 回本分析（Pro）：逐项目算「还差多少才回本」，到期打卡任务在项目卡上亮起来。
4. 打卡任务：每日 / 每周 / 一次性，点一下就打上，连续次数自动累计。
5. 钱包花名册：只记标签与公开地址，主力 / 小号 / 测试分组，分钱包看投入与回收。
6. CSV 导出（Pro）：带 BOM 的 UTF-8 账本，Excel / Numbers 双击就开。
7. 干净到底：不注册、不联网、不连接钱包、不需要私钥，数据只存在这台 iPhone 上。

【Pro 终身版】
一次买断 $0.99（¥6.00），不订阅、不续费：
• 项目数量不限（免费版 2 个）
• 钱包数量不限（免费版 3 个）
• CSV 账本导出
• 逐项目回本分析
• 支持家人共享

【说明】
DropLedger 不是钱包，也不会连接钱包或读取链上余额。它只是一本你自己填的账：数字由你输入，结论由它来算。
本应用不提供任何投资建议。
```

### 审核备注（App Review Notes，非常重要）

```text
1) 本 App 是纯本地工具：没有任何服务器请求，不需要账号，也没有分析 SDK。
2) 功能说明：用户手动记录自己的空投项目成本（Gas / 手续费）与领取奖励（USD），App 只做本地加法与回本计算。
3) 本 App 不连接区块链、不连接钱包、不请求签名，也没有任何输入私钥的入口；钱包页只是标签与公开地址的花名册。
4) 不涉及真实资金流动，App 内没有交易、没有代币、没有提现，唯一的内购是 Pro 终身版解锁（CSV 导出与不限量项目/钱包）。
5) 内购测试：产品 ID com.qgg.dropledger.pro.lifetime，价格 $0.99，NonConsumable，且支持恢复购买。
6) 若要复现示例数据：设置 › 数据 › 恢复示例数据。
```

---

## 二、App Store Connect 设置步骤

1. **新建 App**：平台 iOS，名称 `DropLedger`，主语言简体中文，Bundle ID 选 `com.qgg.dropledger`，SKU 随意（如 `dropledger001`）。
2. **新建内购**：App 内购买项目 → 非消耗型 → 产品 ID `com.qgg.dropledger.pro.lifetime`，参考名称 `DropLedger Pro Lifetime`，价格 $0.99，**开启家人共享**，本地化填中英文名称与描述（见 `Resources/DropLedger.storekit`）。
3. **App 隐私**：选择「不收集数据」（Data Not Collected）。理由：无账号、无网络请求、无第三方 SDK；用户输入的项目与钱包信息只存在设备本地。
4. **年龄分级**：全选「无」，结果 4+。
5. **截图**：至少 6.9 吋一组（1290×2796 或 1320×2868）。建议顺序：账本总览 → 项目详情（流水）→ 打卡任务 → 钱包页 → 回本分析 → Pro 页。
6. **隐私政策网址**：`https://qinjiasu.github.io/DropLedger/privacy-policy.html`
   **技术支持网址**：`https://qinjiasu.github.io/DropLedger/support.html`
   （仓库 Settings → Pages，Source 选 `main` 的 `/docs`）
7. **构建版本**：开发者账号签名 → Archive → 上传 → TestFlight 自查 → 提交审核。

---

## 三、常见拒审风险与应对

| 风险 | 说明 | 应对 |
|---|---|---|
| 4.3 重复 App | 与已有记账类 App 相似度高 | 强调「空投成本 + 回本分析 + 打卡」这一细分场景，截图中体现项目卡与回本条 |
| 2.3.1 隐藏功能 | 付费墙只解锁导出与限额 | App 内明确列出 Pro 权益，审核备注第 4 点写清 |
| 5.1.1 数据收集 | 用户填钱包地址 | 明确「只存本机、不上传、不连接钱包」，App 隐私选「不收集数据」 |
| 3.1.1 内购 | 免费额度 2 / 3 | 免费版可以完整记账，Pro 只是解除数量与导出限制，符合 IAP 规范 |
| 金融类合规 | 涉及加密资产 | 描述里写明「不提供投资建议、不涉及真实交易与代币」，类别选财务 / 工具而非「加密交易」 |

---

## 四、版本记录

- **1.0.0**（2026-12）：首个版本。项目账本、实时结算、回本进度、打卡任务、钱包花名册、CSV 导出、StoreKit 2 终身内购。

---

## 五、工程自检清单

- [ ] `xcodegen generate` 通过，Xcode 打开无红标
- [ ] `Resources/DropLedger.storekit` 在产品 ID 与价格上与 App Store Connect 一致，且 **无 subscriptionGroups**
- [ ] `Info.plist` 的 `CFBundleDisplayName` 是 `DropLedger`，`ITSAppUsesNonExemptEncryption` 为 false
- [ ] AppIcon 1024×1024、RGB、无 alpha
- [ ] 真机跑一遍：新建项目 → 记流水 → 打卡 → 切状态 → 导出 CSV（Pro）→ 删除项目
- [ ] 断网跑一遍，确认没有任何网络请求导致的功能缺失
- [ ] 用沙盒账号（StoreKit 配置或 TestFlight）走通买断与恢复购买
