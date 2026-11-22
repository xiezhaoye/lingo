# feature map · lingo（草稿）

> 方法来自 Lauren Tan《All Code Is Slop (Except Mine)》第 1 张 PPT：
> **feature map + custom CLI = agent checks its own work**。
> 地图回答三件事：**有什么功能、用户怎么一步步点到它、看到什么才算它真的好使**；
> CLI 负责把「看到什么」变成机器可执行的断言。
>
> 生成：2026-11-22，三个执行者（opencode / deepseek-v4.1-flash）并行静态扫描源码，指挥官交叉验收。
> 状态：**草稿**。条目覆盖与锚点已机器校验，成功标准未经运行验证（`?` 结尾即此类）。
> 阅读范围是 git HEAD 的源码；工作区里 `Popover.swift` / `Quick.swift` 有两处未提交改动（快速查询浮层改为窗口下方），草稿未包含。

## 1. 怎么用这份地图

- **人读**：当「这个功能到底怎么算坏」的清单用。想改 UI、重构、给 agent 派活之前，先扫一眼对应小节，确认自己不会踩掉某个入口。
- **agent 读**：任务卡里直接写「按 `docs/feature-map/main-window.md` 的 `main.*` 条目逐条自检」。本目录**已纳入 git**，worktree 里能看到（注意 `功能说明.md` / `架构.md` 仍在仓库根目录且被 `/*.md` 忽略，派活时要给绝对路径或抄进任务卡）。
- **做工具时读**：第 4 节的「CLI 动词待办」是从 290 条功能的「现有 CLI 能验？」列聚合出来的，直接就是下一步的施工清单。
- ID 是稳定契约（`popover.word.lookup`、`main.input.route.doc`、`set.llm.test`…），测试用例、CLI 断言、bug 单都引用 ID，不引用行号。

## 2. 分片索引

| 文件 | 范围 | 条目 | 说明 |
|---|---|---|---|
| [entry.md](entry.md) | 菜单栏 / 系统主菜单 / 4 个全局快捷键 / 取词浮层三形态 / 快速查询面板 / HUD / 朗读 / 权限 | 116 | ID 前缀 `menubar.*` `hotkey.*` `popover.*` `quick.*` `hud.*` `speech.*` `perm.*` |
| [main-window.md](main-window.md) | 主窗口外壳 / 左栏历史 / 万能输入框路由 / 词语页 / 文章页 / 文档页 | 90 | ID 前缀 `main.*` |
| [settings-services.md](settings-services.md) | 设置五页签 / 历史存储与合并 / 同步文件夹 / Magpie·Google·DeepL / 词典 / 文档读取 | 84 | ID 前缀 `set.*` `hist.*` `sync.*` `svc.*` `dict.*` `doc-read.*` |

合计 **290 条**，275 个唯一源码锚点；机器校验：273 个落在非空代码行，2 个偏一行（`Popover.swift:129`、`:380`，实际内容在相邻行），无重复 ID、无缺锚点行。

## 3. 验证层现状（2026-11-22 实测）

lingo 已经有一个不错的 custom CLI 雏形：**单个二进制 + 子命令，不需要跑完整 App**。

| 命令 | 验什么 | 实测结果 | 局限 |
|---|---|---|---|
| `--dump <词…>` | 系统词典 + ECDICT 解析 | ✅ `--dump rationale` 输出词头、音标、`柯林斯 ★`、3 条释义带例句 | 只覆盖词典，不覆盖查询链路上的中文候选、未命中、历史写入 |
| `--snap <kind> <out.png> [dark] [--scale N]` | 各页面离屏渲染 | ✅ 14 个 kind 全部产出 PNG：`popover/word/zh/trans/trans-error/doc/doc-empty/doc-error/keys/llm/api/voice/general/dock-icon` | 只验「静态长什么样」，不验交互与流式；`quick`/`hud` 等界面没有 kind |
| `--snap … dark` | 暗色主题 | ✅ `--snap popover … dark` 正常出图 | 明暗两套要各跑一遍才知道令牌有没有漏 |
| `--wintest` | 主窗口三个交通灯按钮位置 | ✅ 输出 `(20,464) (40,464) (60,464)`，`hidden: false` | 只此一项，窗口缩放/多屏没覆盖 |
| `--public-snapshot` | 公开截图不写用户历史 | ⚠️ 实测：`--snap word` 会读到真实 `history.json`（截图里直接出现用户 71 个真实单词）；只在退出前未落盘，**不能依赖** | 读侧没有隔离；`--snap word/zh/trans/doc` 走 `MainModel.shared.lookup(record: true)` |

已经能用现有 CLI 断言的（举三例）：
`--dump rationale` 断言词头与释义（`dict.*`）；`--snap doc-error` 断言失败段落样式（`main.doc.segfail`）；`--snap llm` 断言设置页控件布局（`set.llm.*`）。

## 4. 缺口 → CLI 动词待办（按价值排序）

从三份地图的「现有 CLI 能验？」列聚合：**71 条**现有 CLI 就能验（`--snap` / `--dump` / `--wintest`），**128 条**写的是「无（建议加 …）」，**78 条**需要真人操作（拖放、听声音、系统面板），**13 条**部分可验。也就是 **216 / 290 条目前没有机器断言**。归成 5 个动词：

| # | 待加 | 解决哪一类 | 覆盖条目来源 | 备注 |
|---|---|---|---|---|
| 1 | `--menu-dump` | 打印所有菜单项：标题 / enabled / 勾选态 / keyEquivalent | `menubar.*`（约 30 条） | 一条命令就能验下拉菜单、系统主菜单、快捷键提示、自动取词勾选态 |
| 2 | `--ax-dump` + `--click <可访问名>` + `--type <文本>` | 打印当前窗口的辅助功能树并按名字点击/输入 | `popover.*`、`main.*`、`set.*` 的交互条目 | 相当于演讲里的 `snapshot` + `aria-click --accessible-name`；这是收益最大的一件 |
| 3 | `--state-dir <tmp>` 状态隔离 | 历史 / UserDefaults / 缓存全部指向临时目录 | 全部 290 条的前置条件 | 先做这个，否则任何自动化都会污染真实数据（当前 `--snap word` 就踩这条） |
| 4 | `--selftest <translate\|sync\|update\|dict> --endpoint <local>` | 打本地假服务端，验缓存命中、错误文案、同步写入、更新检查 | `svc.*` `sync.*` `set.*.test`（约 40 条） | 外部依赖一律做成可注入地址，禁止真调 Google / DeepL / GitHub |
| 5 | `--snap` 补 kind：`quick` `hud` `menubar` `word-miss` `zh-error` `trans-empty` `trans-stream` `poploading` `popover-missing` | 补齐现有界面的静态证据 | 约 25 条 | 成本最低，先做，直接让「无」变「有」 |

顺序建议：**3 → 5 → 1 → 2 → 4**。先隔离状态，再补便宜的静态证据，然后才是交互与外部依赖。

## 5. 指挥官复核（哪些结论已确认）

### 已确认成立
- **品牌名漂移**：`功能说明.md` 通篇写「kiti」，代码与 README 全是「lingo」。
- **整套「快速查询」不在文档里**：`Quick.swift`（Spotlight 式面板、`⌥Q`、停顿 650ms 自动预览、回车提交）在 `功能说明.md` 的菜单栏与快捷键两节都查不到。
- **「取词诊断…」菜单项**（`main.swift:256`）文档未列，会弹一个含授权状态、开关状态、最近 8 次划选手势的对话框。
- **菜单实际有 10 项**（比文档多「快速查询」「取词诊断…」），系统主菜单还多出「lingo」「文件」两个顶级菜单，以及 `⌥＋/⌥－/⌘＋/⌘－/⌥0` 一组缩放快捷键。
- **模式名不同**：系统菜单写「查词 / 查句 / 文档」，文档写「词语 / 文章 / 文档」。

### 已确认误报，不要照抄
- `main-window.md` 差异清单说「主窗口内双击查词未接通」。**功能是通的**：`main.swift:55` 的本地鼠标监听在 `clickCount >= 2` 后读 `firstResponder` 的 `NSTextView` 选区再弹浮层，不经过 `WordTextView.onWord`。
- 但 `main-window.md` 的另一半是对的：`WordTextView.onWord` 是**死代码**——全仓只有赋值、没有 `mouseDown` 或手势去调用它。建议清理，或改成真正实现双击（本地监听那条路对非 `NSTextView` 场景不可靠）。

### 需要你确认
- `功能说明.md` 里「一律不调大模型」「单词 ≤41 字符」等硬约束，与代码小有出入（英文还要求首字符字母、其余仅字母/撇号/连字符）。是以文档为准改代码，还是以代码为准改文档？

## 6. 下一步

1. **收口文档漂移**：把第 5 节「已确认成立」的 5 条更新回 `功能说明.md`（这份才是给 UI agent 看的契约）。
2. **做 `--state-dir` 与 `--menu-dump`**：前者是所有自动化的前提，后者一次覆盖约 30 条。
3. **补 `--snap` 缺的 kind**：成本最低，立刻把约 25 条从「无」变「有」。
4. 上面三步做完，再动 `--ax-dump`/`--click`（交互层）和 `--selftest`（外部依赖层）。
