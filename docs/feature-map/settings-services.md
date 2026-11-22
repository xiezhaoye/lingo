# feature map · 设置与服务层草稿

> 生成方式：静态阅读源码，未运行应用。`?` 结尾表示未经运行验证的推断。
> ID 前缀：set.keys / set.llm / set.api / set.voice / set.general / hist / sync / svc / dict / doc-read
> 分片范围：设置窗口五页签、历史与同步、翻译服务、词典数据、文档读取。菜单栏/快捷键触发、浮层、主窗口布局由其他分片覆盖，本文件只在服务行为需要落点时引用。

## 设置 · 页签导航

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| set.nav.tabs | 打开设置并切换五个页签 | 菜单栏图标 → 「设置…」；或主窗口左下齿轮 → 标题栏显示「设置」 | 左栏出现「通用 / 快捷键 / 大模型 / 翻译 API / 朗读」；右侧标题随页签变为对应页名，并显示一行业务描述 | `--snap keys out.png`、`--snap llm out.png`、`--snap api out.png`、`--snap voice out.png`、`--snap general out.png`（只验各页渲染，不验点击切换） | `app/Sources/kiti/SettingsView.swift:167` |

## 设置 · 快捷键页

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| set.keys.toggle | 自动取词开关快捷键 | 设置 → 快捷键 → 「快捷键」组 → 点「自动取词开关」右侧快捷键框 | 框内默认显示 `⌥D`；录制完成后显示新的修饰键+键名组合，并立即重新注册全局热键 | `--snap keys out.png`（只验默认/已存显示；录制与注册需人工或键事件注入） | `app/Sources/kiti/SettingsView.swift:216` |
| set.keys.main | 打开主窗口快捷键 | 设置 → 快捷键 → 点「打开主窗口」右侧快捷键框 | 默认显示 `⌥␣`；录制后显示新组合 | `--snap keys out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:217` |
| set.keys.quick | 快速查询快捷键 | 设置 → 快捷键 → 点「快速查询」右侧快捷键框 | 默认显示 `⌥Q`；行内提示「弹出搜索框，停顿或回车后直接显示翻译」 | `--snap keys out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:218` |
| set.keys.clip | 翻译剪贴板内容快捷键 | 设置 → 快捷键 → 点「翻译剪贴板内容」右侧快捷键框 | 默认显示 `⌥⇧T` | `--snap keys out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:219` |
| set.keys.speak | 朗读选中文字快捷键 | 设置 → 快捷键 → 点「朗读选中文字」右侧快捷键框 | 默认显示 `⌥S` | `--snap keys out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:220` |
| set.keys.record | 录制新快捷键的交互 | 点任一快捷键框 → 进入监听状态 → 按组合键 | 框内文字变为「按下新的快捷键…」；按带修饰键的组合后恢复显示新组合并停止监听；按 Esc 取消；无修饰键时只响系统提示音、不改变 | 无（建议加 `--selftest hotkey --inject keycode:2 mods:option`，断言 UserDefaults 里的 Shortcut 变化） | `app/Sources/kiti/SettingsView.swift:45` |
| set.keys.autoPick | 自动取词总开关 | 设置 → 快捷键 → 「取词行为」→ 「自动取词」 | 开关位置改变并写入 UserDefaults；菜单栏图标同步变为禁用/正常外观（图标本身需看菜单栏） | `--snap keys out.png`（验开关外观）；菜单栏图标变化需人工 | `app/Sources/kiti/SettingsView.swift:223` |
| set.keys.autoSentence | 选中句子自动翻译 | 设置 → 快捷键 → 「取词行为」→ 「选中句子自动翻译」 | 开关位置改变；关闭时行内提示先显示「翻译」胶囊 | `--snap keys out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:224` |
| set.keys.blacklist | 不取词的 App 黑名单 | 设置 → 快捷键 → 「取词行为」→ 「在这些 App 中不取词」文本框 | 每行一个 Bundle ID；默认值是 `com.apple.Terminal` 与 `com.googlecode.iterm2`；内容写入 UserDefaults 的 `blacklist` | 无（建议加 `--dump settings` 打印 `blacklistSet`，或 `--selftest pick --bundle com.apple.Terminal` 断言被忽略） | `app/Sources/kiti/SettingsView.swift:225` |
| set.keys.accessibility | 辅助功能授权状态 | 设置 → 快捷键 → 「权限」→ 「辅助功能」 | 已授权时显示绿点和「已允许」；未授权时显示主按钮「去授权」；点「刷新」重新读取系统授权状态 | `--snap keys out.png`（可看到当前状态）；授权面板本身需人工 | `app/Sources/kiti/SettingsView.swift:232` |

## 设置 · 大模型页

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| set.llm.provider | 默认翻译服务选择 | 设置 → 大模型 → 「默认翻译服务」→ 「默认服务」下拉 | 菜单显示并选中「Magpie（本机网关）」「Google 翻译」「DeepL」之一；选择后写入 UserDefaults | `--snap llm out.png`（验当前选中项） | `app/Sources/kiti/SettingsView.swift:244` |
| set.llm.otherLang | 外语语种选择 | 设置 → 大模型 → 「默认翻译服务」→ 「外语」下拉 | 菜单项为「英语 / 日语 / 韩语 / 法语 / 德语 / 西班牙语 / 俄语」；选中值写入 `otherLang`，同时影响「默认方向」的显示文字 | `--snap llm out.png`（验当前值） | `app/Sources/kiti/SettingsView.swift:245` |
| set.llm.direction | 默认翻译方向 | 设置 → 大模型 → 「默认翻译服务」→ 「默认方向」下拉 | 选项为「英语 → 中文」「中文 → 英语」「自动检测」（随外语设置变化）；选择写入 `direction2` | `--snap llm out.png`（验当前值） | `app/Sources/kiti/SettingsView.swift:246` |
| set.llm.url | 大模型接口地址 | 设置 → 大模型 → 「大模型（OpenAI 兼容接口）」→ 「接口地址」输入框 | 输入框显示默认 `http://127.0.0.1:3425`；修改后写入 UserDefaults | `--snap llm out.png`（验显示值） | `app/Sources/kiti/SettingsView.swift:249` |
| set.llm.key | 大模型 API Key | 设置 → 大模型 → 「API Key」密码框 | 输入内容以圆点显示；写入 macOS 钥匙串 service `app.kiti.mac`、account `llm` | 无（建议加 `--selftest keychain --account llm --check-nonempty`；不要打印 Key 本身） | `app/Sources/kiti/SettingsView.swift:250` |
| set.llm.model | 模型名与模型列表 | 设置 → 大模型 → 「模型」输入框 / 右侧下拉 / 「获取列表」 | 手动输入会写入 `model`；下拉在未获取时给出 `workbuddy/glm-5.3-flash`、`workbuddy/deepseek-v4.1-flash`、`auto/gemini-3.8-flash`；点「获取列表」后菜单换成接口返回的 flash/haiku/mini 模型 id | 无（建议加 `--selftest llm-models --endpoint http://127.0.0.1:<port>` 对本地假服务端断言菜单内容；失败时可见文字「获取模型列表失败」） | `app/Sources/kiti/SettingsView.swift:251` |
| set.llm.temp | 采样温度 | 设置 → 大模型 → 「温度」滑杆 | 滑杆右侧数字随拖动显示 `0.0` 到 `1.0`（步长 0.1），并写入 `llmTemp` | `--snap llm out.png`（验当前数值） | `app/Sources/kiti/SettingsView.swift:261` |
| set.llm.proxy | 远程接口走代理开关 | 设置 → 大模型 → 「远程接口走代理」 | 开关位置改变并写入 `llmProxy`；行内提示本机地址始终直连、代理在「翻译 API」页设置 | `--snap llm out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:267` |
| set.llm.test | 测试大模型连接 | 设置 → 大模型 → 点「测试连接」 | 按钮右侧先出现「测试中…」，随后变为「可用 · X 秒 · “译文前 24 字”」；失败时为「Magpie 没有响应：<原因>」「翻译服务返回错误：HTTP …」「网络连接失败：…」等 | 无（建议加 `--selftest llm --endpoint http://127.0.0.1:<port>` 对本地假 OpenAI SSE 服务端跑一次，断言返回前缀「可用 ·」） | `app/Sources/kiti/SettingsView.swift:268` |
| set.llm.prompt | 自定义系统提示词 | 设置 → 大模型 → 「提示词」→ 「系统提示词」大文本框 | 输入内容写入 `llmPrompt`；提示称留空用内置提示词、`{target}` 代表目标语言；实际替换只会在下一次翻译请求体中体现 | 无（建议加 `--selftest llm --dump-request`，对假服务端断言 system content 已替换 `{target}`） | `app/Sources/kiti/SettingsView.swift:276` |

## 设置 · 翻译 API 页

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| set.api.googleKey | Google 翻译 API Key | 设置 → 翻译 API → 「Google 翻译」→ 「API Key」密码框 | 圆点显示；写入钥匙串 service `app.kiti.mac`、account `google` | 无（建议加 `--selftest keychain --account google --check-nonempty`） | `app/Sources/kiti/SettingsView.swift:286` |
| set.api.googleTest | 测试 Google 连接 | 设置 → 翻译 API → Google 组 → 点「测试连接」 | 先显示「测试中…」；成功显示「可用 · X 秒 · “译文前 24 字”」；未填 Key 显示「还没有填 API Key：在设置 → 翻译 API 里填入 Google 翻译 API Key。」；网络失败显示「网络连接失败：…」 | 无（建议加 `--selftest google --endpoint http://127.0.0.1:<port>`；现实现会真实请求 Google 并计费） | `app/Sources/kiti/SettingsView.swift:287` |
| set.api.deeplKey | DeepL API Key | 设置 → 翻译 API → 「DeepL」→ 「API Key」密码框 | 圆点显示；写入钥匙串 account `deepl`；行内提示免费版 Key 以 `:fx` 结尾 | 无（建议加 `--selftest keychain --account deepl --check-nonempty`） | `app/Sources/kiti/SettingsView.swift:295` |
| set.api.deeplTest | 测试 DeepL 连接 | 设置 → 翻译 API → DeepL 组 → 点「测试连接」 | 先显示「测试中…」；成功显示「可用 · X 秒 · “译文前 24 字”」；未填 Key 显示「还没有填 API Key：在设置 → 翻译 API 里填入 DeepL API Key。」 | 无（建议加 `--selftest deepl --endpoint http://127.0.0.1:<port>`；现实现会真实请求 DeepL 并计费） | `app/Sources/kiti/SettingsView.swift:296` |
| set.api.proxyOn | 使用代理开关 | 设置 → 翻译 API → 「网络代理（Google、DeepL 使用）」→ 「使用代理」 | 开关位置改变并写入 `proxyOn`；关闭时行内提示「关闭时直连」 | `--snap api out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:304` |
| set.api.proxyType | 代理类型 | 设置 → 翻译 API → 「类型」下拉 | 菜单选项为 `SOCKS5` 与 `HTTP`；选择写入 `proxyType` | `--snap api out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:305` |
| set.api.proxyHost | 代理地址 | 设置 → 翻译 API → 「地址」输入框 | 默认显示 `127.0.0.1:7890`；格式要求 `host:port`；写入 `proxyHost` | `--snap api out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:306` |
| set.api.proxyTest | 测试代理 | 设置 → 翻译 API → 代理组 → 点「测试代理」 | 先显示「测试中…」；代理关闭时显示「代理已关闭，将直连」；可用显示「代理可用」；失败显示「连接失败：…」 | 无（建议加 `--selftest proxy --host 127.0.0.1:<port>` 对本地代理或直接设一个不可达端口） | `app/Sources/kiti/SettingsView.swift:307` |

## 设置 · 朗读页

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| set.voice.en | 英文朗读声音 | 设置 → 朗读 → 「英文声音」下拉 | 首项「系统默认」；其余为已安装英文声音，标签形如「名字（高级/增强） · en-US」；选择写入 `voiceEN` | `--snap voice out.png`（可验菜单当前显示，不展开菜单） | `app/Sources/kiti/SettingsView.swift:335` |
| set.voice.zh | 中文朗读声音 | 设置 → 朗读 → 「中文声音」下拉 | 同样以「系统默认」开头，其余为 `zh` 前缀声音；写入 `voiceZH` | `--snap voice out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:338` |
| set.voice.rate | 朗读语速 | 设置 → 朗读 → 「语速」下拉 | 选项为「0.6× / 0.8× / 1×（正常） / 1.2× / 1.4×」；写入 `speechRate` | `--snap voice out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:341` |
| set.voice.autoSpeak | 查询后自动发音 | 设置 → 朗读 → 「查询后自动发音」开关 | 开关位置改变并写入 `autoSpeak`；开启后查词会调用朗读 | `--snap voice out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:344` |
| set.voice.accent | 自动发音口音 | 设置 → 朗读 → 「自动发音口音」下拉 | 选项「美音」「英音」；写入 `autoSpeakAccent` 为 `en-US` 或 `en-GB` | `--snap voice out.png`（静态显示） | `app/Sources/kiti/SettingsView.swift:345` |
| set.voice.preview | 试听英文/中文声音 | 设置 → 朗读 → 「试听」→ 点「英文」或「中文」 | 系统扬声器朗读固定句子；英文为 `Serendipity is a lovely word.`，中文为「机缘凑巧，是一个很美的词。」；界面本身没有状态文字 | 需人工（听声音）；无 CLI 可断言出声 | `app/Sources/kiti/SettingsView.swift:348` |

## 设置 · 通用页（含历史导出/导入、同步文件夹）

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| set.general.launch | 开机自启 | 设置 → 通用 → 「通用」→ 「开机自启」开关 | 开关位置改变并写入 `launchAtLogin`；macOS 13+ 会调用 `SMAppService.mainApp.register/unregister`，失败被静默吞掉，界面无额外提示 | 无（建议加 `--selftest login-item` 打印 `SMAppService` 注册状态） | `app/Sources/kiti/SettingsView.swift:359` |
| set.general.quitOnClose | 关闭主窗口时退出 lingo | 设置 → 通用 → 「关闭主窗口时退出 lingo」开关 | 开关写入 `quitOnClose`；开启后点主窗口红点，lingo 进程退出（菜单栏图标消失） | 需人工（看进程/菜单栏）；`--snap general out.png` 只验开关外观 | `app/Sources/kiti/SettingsView.swift:360` |
| set.general.dock | 在 Dock 中显示 | 设置 → 通用 → 「在 Dock 中显示」开关 | 开关写入 `showInDock`；改变后应用激活策略在 `.regular` 与 `.accessory` 之间切换，Dock 图标即时出现/消失 | 需人工（看 Dock）；无 CLI 断言激活策略 | `app/Sources/kiti/SettingsView.swift:361` |
| set.general.diag | 取词诊断 | 设置 → 通用 → 点「取词诊断」右侧「查看…」 | 弹出标题为「取词诊断」的系统对话框，正文含「辅助功能授权：已授权/未授权」「自动取词开关：开/关」「鼠标监听：已启动/未启动」「选句子自动翻译」「最近的划选手势」 | 无（建议加 `--dump diag`，把同一份诊断字符串输出到标准输出） | `app/Sources/kiti/SettingsView.swift:362` |
| set.general.uiScale | 界面大小 | 设置 → 通用 → 「界面大小」下拉 | 选项「60% / 75% / 90% / 100%（默认） / 115% / 130% / 150%」；选择后窗口与内容立即缩放，并写入 `uiScale` | 部分（`--snap general out.png --scale 1.17` 只做本次渲染覆盖，不写回偏好；缩放行为需人工） | `app/Sources/kiti/SettingsView.swift:363` |
| set.general.export | 导出历史 | 设置 → 通用 → 「历史记录」→ 点「导出…」 | 弹出保存面板，默认文件名 `kiti-history-YYYYMMDD.json`；保存成功后屏幕顶部 HUD 出现「已导出 X 个词、Y 篇、Z 份文档」；失败为「导出失败：…」 | 无（建议加 `--selftest history --export /tmp/out.json` 绕过保存面板，断言文件存在且可解码） | `app/Sources/kiti/SettingsView.swift:368` |
| set.general.import | 导入历史 | 设置 → 通用 → 「历史记录」→ 点「导入…」 | 弹出打开面板并只接受 JSON；成功后 HUD 出现「已导入 X 个词、Y 篇、Z 份文档」；文件不可解码时出现「这不是 lingo 的历史记录文件」 | 无（建议加 `--selftest history --import /tmp/in.json`，断言合并后 counts 与 `history.json` 变化） | `app/Sources/kiti/SettingsView.swift:369` |
| set.general.syncChoose | 选择同步文件夹 | 设置 → 通用 → 「同步文件夹」→ 点「选择…」 | 弹出目录选择面板，提示「选择一个所有设备都能访问的文件夹（例如挂载的 NAS 共享目录）」；选好后右侧路径变为 `~/...` 缩写显示，并立即执行一次同步，下方出现「已同步（合并 N 台设备）· H:mm:ss」或错误文案 | 部分（`--snap general out.png` 只显示已存路径；选择目录需人工或注入） | `app/Sources/kiti/SettingsView.swift:375` |
| set.general.syncDisable | 停用同步文件夹 | 设置 → 通用 → 同步文件夹右侧「停用」 | 路径文字恢复为「未设置」；「立即同步」整行消失；UserDefaults 的 `syncFolder` 被清空 | `--snap general out.png`（可验「未设置」外观） | `app/Sources/kiti/SettingsView.swift:376` |
| set.general.syncNow | 立即同步 | 设置 → 通用 → 同步文件夹设置后 → 「立即同步」→ 点「同步」 | 该行提示文字变为「已同步（合并 N 台设备）· H:mm:ss」；共享目录中出现/更新 `kiti-history-<deviceID>.json`；失败时变为「找不到文件夹（NAS 是否已连接？）」或「写入失败：…」 | 无（建议加 `--selftest sync --folder /tmp/testsync`，断言设备文件生成与结果文案） | `app/Sources/kiti/SettingsView.swift:381` |
| set.general.version | 当前版本显示 | 设置 → 通用 → 「版本与更新」→ 「当前版本」 | 显示 `vX.Y.Z` 或 `vX.Y.Z (build)`，取自 `CFBundleShortVersionString` / `CFBundleVersion`，缺省版本为 `0.1.3` | `--snap general out.png`（验文字） | `app/Sources/kiti/SettingsView.swift:386` |
| set.general.update | 检查与安装更新 | 设置 → 通用 → 「软件更新」→ 点「检查更新」 | 状态依次显示「正在检查…」→「已是最新版本」+「重新检查」，或「发现新版本 vX」+「点击更新」；下载时「正在下载更新…」「正在安装并重启…」；失败显示错误文字 +「重试」 | 无（建议加 `--selftest update --feed /tmp/release.json`；现实现固定请求 api.github.com 的 latest release） | `app/Sources/kiti/SettingsView.swift:396` |

## 历史存储与合并

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| hist.file | 历史落盘位置 | 任意成功查词 / 翻译 / 文档翻译后 | `~/Library/Application Support/kiti/history.json` 存在且是 JSON，含 `words`、`articles`、`docs` 三个数组 | 部分（`--dump rationale` 只读词典、不写历史；建议加 `--selftest history --path` 打印路径并断言文件） | `app/Sources/kiti/History.swift:33` |
| hist.caps | 历史容量上限 | 主窗口左栏底部计数 / 设置导入导出 | 单词最多 1000 条、文章最多 500 条、文档最多 50 条；主窗口显示「最近 X 词」「最近 X/500 篇」「最近 X/50 份」 | 无（建议加 `--selftest history --seed 1001` 断言截断到 1000） | `app/Sources/kiti/History.swift:31` |
| hist.wordFirst | 单词去重并保留首次记录 | 重复查询同一个词 | 左栏不会新增第二行，原有条目的日期/位置不变；比较时忽略大小写 | 无（建议加 `--selftest history --lookup run --lookup Run` 断言 words 只有一条） | `app/Sources/kiti/History.swift:62` |
| hist.articleLatest | 文章/文档按 id 保留最新 | 同一篇文章重译后保存，或导入/同步同 id 记录 | `history.json` 中同一 id 只留一条，`t` 为较晚的一次；列表顺序按 `t` 倒序 | 无（建议加 `--selftest history --merge a.json b.json` 断言同 id 取较新） | `app/Sources/kiti/History.swift:66` |
| hist.mergeCaps | 合并后统一截断排序 | 导入或同步后 | 合并结果先按 `t` 倒序，再分别截到 1000/500/50；不会超过上限 | 无（建议并入 `--selftest history --merge`） | `app/Sources/kiti/History.swift:69` |
| hist.exportJSON | 导出文件格式 | 设置 → 通用 → 「导出…」保存后 | 文件为标准 JSON，日期为 ISO8601 字符串，键按字母排序；重新导入可被同一解码器读取 | 无（建议加 `--selftest history --export /tmp/x.json`，用 `--dump history /tmp/x.json` 校验结构） | `app/Sources/kiti/History.swift:49` |
| hist.importInvalid | 导入非 lingo 文件 | 设置 → 通用 → 「导入…」选一个非历史 JSON | 屏幕顶部 HUD 出现「这不是 lingo 的历史记录文件」；本机历史不变 | 无（建议并入 `--selftest history --import-invalid`） | `app/Sources/kiti/History.swift:95` |
| hist.publicSnapshot | 公开快照不读写真实历史 | 命令行 `--snap main out.png --public-snapshot`（kind 必须走 default 分支） | 截图里的左栏固定为 `rationale / curious / clarity / design` 四条样例；查询 `rationale` 以 `record: false` 执行，不向真实 `history.json` 追加 | `--snap main out.png --public-snapshot`（可验样例；真实历史是否未变需在运行前后比较文件哈希。注意 `--snap word` 走另一分支，不享受此保护） | `app/Sources/kiti/main.swift:376` |

## 同步文件夹

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| sync.deviceFile | 每台设备只写自己的文件 | 设置 → 通用 → 选择同步文件夹并同步 | 共享目录出现 `kiti-history-<8位deviceID>.json`；不会覆盖其他设备的同名模式文件 | 无（建议加 `--selftest sync --folder /tmp/testsync`，断言文件名前缀与 deviceID 稳定） | `app/Sources/kiti/History.swift:113` |
| sync.pullMerge | 拉取并合并其他设备文件 | 点「同步」或启动/定时同步 | 读取目录下所有 `kiti-history-*.json`（排除自己的），合并后回写自己的文件；提示「已同步（合并 N 台设备）· H:mm:ss」，N 为成功读取的其他文件数 | 无（建议加 `--selftest sync --folder /tmp/testsync --seed-other 2`，断言 N=2 且 words 合并） | `app/Sources/kiti/History.swift:118` |
| sync.missingFolder | 同步目录不可用 | 设置 → 通用 → 已选路径但 NAS 未挂载 → 点「同步」 | 该行提示变为「找不到文件夹（NAS 是否已连接？）」，历史文件不写 | 无（建议加 `--selftest sync --folder /nonexistent`，断言该文案） | `app/Sources/kiti/History.swift:112` |
| sync.writeFail | 同步写入失败 | 同步目录只读或无权限 → 点「同步」 | 该行提示变为「写入失败：<系统错误>」；内存中的合并结果仍会先保存到本机 | 无（建议加 `--selftest sync --folder <chmod 500 的临时目录>`） | `app/Sources/kiti/History.swift:123` |
| sync.auto | 启动与每 10 分钟自动同步 | 已设置同步文件夹后启动 lingo | 启动时执行一次；之后每 600 秒执行一次；可观测为共享目录设备文件的修改时间更新，界面无 HUD | 无（建议加 `--selftest sync --watch 12s` 加速定时器并断言至少两次写入） | `app/Sources/kiti/main.swift:85` |

## 翻译服务（Magpie / Google / DeepL）

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| svc.direction | 自动判断翻译方向 | 主窗口输入英文或中文句子后回车 | 「译文」标题右侧方向胶囊显示例如「英语 → 中文」或「中文 → 英语」；目标语言按字符集自动选择 | 无（建议加 `--selftest direction --text "你好"`，断言 dst 与 src） | `app/Sources/kiti/Translator.swift:56` |
| svc.directionSwap | 手动交换翻译方向 | 查句页点方向胶囊 | 胶囊两端语言互换，并立即用新方向重译；之后 `dirLocked` 为真，改原文也不自动改方向 | 需人工（点胶囊看文字变化）；无 CLI | `app/Sources/kiti/MainWindow.swift:279` |
| svc.cacheHit | 翻译缓存命中 | 用相同 provider、目标语言和原文再翻译一次 | 译文立即出现，不经过逐字增长；不会产生新的网络请求；缓存键由 provider、目标语言和原文三段拼接，最多 300 条，先进先出淘汰 | 无（建议加 `--selftest translate --text hello --twice`，用假服务端统计请求数应为 1） | `app/Sources/kiti/Translator.swift:77` |
| svc.retranslate | 重新翻译跳过缓存 | 查句页 → 点刷新图标（提示「重新翻译」） | 译文先清空，再重新流式/整段出现；会再次请求服务；按钮在加载中可能短暂无文字反馈 | 无（建议加 `--selftest translate --text hello --skip-cache`，断言假服务端收到第二次请求） | `app/Sources/kiti/MainWindow.swift:759` |
| svc.magpieStream | Magpie 流式输出 | 默认服务为 Magpie，翻译一段文字 | 译文逐字增长；未完成时末尾显示琥珀色块 `▍`；完成后块消失，状态落为完成并保存文章 | 无（建议加 `--selftest translate --endpoint http://127.0.0.1:<port>/v1/chat/completions`，假 SSE 分块返回，断言输出拼接正确） | `app/Sources/kiti/Translator.swift:107` |
| svc.magpieDown | Magpie 不可达 | 本机网关未启动时翻译句子 | 失败卡片标题「Magpie 没有响应」，详情形如 `http://127.0.0.1:3425 无法连接。词典查询不受影响。` | 无（建议加 `--selftest translate --endpoint http://127.0.0.1:1`，断言标题与详情） | `app/Sources/kiti/Translator.swift:146` |
| svc.googleMissingKey | Google 未填 Key | 默认服务切到 Google，未填 Key 时翻译 | 失败卡片标题「还没有填 API Key」，详情「在设置 → 翻译 API 里填入 Google 翻译 API Key。」 | 无（建议加 `--selftest translate --provider google --key ""`，断言不发起网络请求） | `app/Sources/kiti/Translator.swift:155` |
| svc.googleSuccess | Google 翻译成功 | 默认服务为 Google，Key 有效 | 译文一次性出现；底部状态栏显示「Google 翻译」；无流式光标 | 无（建议加 `--selftest translate --provider google --endpoint http://127.0.0.1:<port>`，假 v2 响应返回 `translatedText`） | `app/Sources/kiti/Translator.swift:154` |
| svc.deeplHostFree | DeepL 免费版主机选择 | 默认服务为 DeepL，Key 以 `:fx` 结尾 | 请求发往 `api-free.deepl.com`；非 `:fx` 发往 `api.deepl.com`；界面只体现为成功译文或失败卡片 | 无（建议加 `--selftest deepl --key xxx:fx --dump-host`，断言主机名） | `app/Sources/kiti/Translator.swift:172` |
| svc.deeplMissingKey | DeepL 未填 Key | 默认服务切到 DeepL，未填 Key 时翻译 | 失败卡片标题「还没有填 API Key」，详情「在设置 → 翻译 API 里填入 DeepL API Key。」 | 无（建议加 `--selftest translate --provider deepl --key ""`） | `app/Sources/kiti/Translator.swift:171` |
| svc.providerHttpError | 翻译服务返回 HTTP 错误 | 任一 HTTP 服务返回 4xx/5xx | 失败卡片标题「翻译服务返回错误」，详情以 `HTTP <code>` 开头并附响应体前 200 字 | 无（建议加 `--selftest translate --endpoint <返回 401 的假服务端>`，断言详情前缀） | `app/Sources/kiti/Translator.swift:190` |
| svc.proxyRouting | 代理只用于 Google/DeepL | 开启代理后分别翻译 Magpie / Google / DeepL | Magpie 的 `127.0.0.1/localhost/.local` 地址仍直连；Google/DeepL 走所设 SOCKS5 或 HTTP 代理；不开启代理时显式清空代理字典，不继承系统代理 | 无（建议加 `--selftest proxy --echo`，让本地回显服务端记录是否收到请求；本机地址应始终能通） | `app/Sources/kiti/Translator.swift:203` |
| svc.testFormat | 设置页「测试」结果格式 | 设置 → 大模型/翻译 API → 点「测试连接」 | 成功统一为「可用 · X 秒 · “译文前 24 字”」；失败统一为「<错误标题>：<详情前 120 字>」 | 无（建议加 `--selftest llm --endpoint <假服务端>` 断言前缀「可用 ·」） | `app/Sources/kiti/Translator.swift:215` |
| svc.suggestEnDict | 中文词的本地英文候选 | 主窗口输入中文（如「章鱼」）后回车 | 标题下出现「英文」分组，候选来自系统汉英词典释义中的英文词，最多 8 个按钮；底部提示「点一个英文词，查看它的词条」 | 部分（`--dump 章鱼` 可验系统词典的汉英释义，但候选提取逻辑未单独输出；建议加 `--dump-cands 章鱼`） | `app/Sources/kiti/MainWindow.swift:200` |
| svc.suggestEnRemote | 词典没有候选时向翻译服务要词 | 输入一个系统词典查不到英文对应词的中文词 | 先显示「正在查找…」，随后出现最多 3 个英文候选按钮；服务无结果时显示「没有得到英文结果」「可以换个说法再试。」；服务报错时显示对应错误标题与详情 | 无（建议加 `--selftest suggest --text 章鱼 --endpoint <假服务端>`，断言候选拆分与去重） | `app/Sources/kiti/MainWindow.swift:213` |
| svc.translateFailureUI | 翻译失败态 | 任一翻译请求失败 | 「译文」区域出现警告图标、错误标题与详情；原有「重新翻译」按钮仍在，可重试；不会把失败文本写进缓存 | 无（建议加 `--snap trans-error out.png` 只能验渲染；行为需 `--selftest translate --fail`） | `app/Sources/kiti/MainWindow.swift:764` |

## 词典与文档读取

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| dict.lookup | 系统词典查词 | 主窗口输入 `rationale` 回车 | 显示 28pt 词头、美/英音标、按词性分组的释义和例句；左栏新增该词；底部显示「系统词典 · 牛津英汉汉英」 | `--dump rationale`（打印词头、音标、ECDICT chips 与全部义项） | `app/Sources/kiti/Dictionary.swift:54` |
| dict.inflection | 变形词回退到原形 | 主窗口输入 `running` 回车 | 词头通常显示为 `run` 或词典给出的原形，并列出对应释义 | `--dump running`（打印解析后的词头与义项） | `app/Sources/kiti/Dictionary.swift:66` |
| dict.notFound | 词典查不到 | 主窗口输入一个系统词典没有的词 | 页面显示「系统词典里没有“X”」「可以把它交给翻译服务。」以及主按钮「翻译这个词」 | `--dump <生僻词>`（输出 `<词>: nil`） | `app/Sources/kiti/MainWindow.swift:704` |
| dict.chips | ECDICT 标签 chips | 查到常见英文词后 | 词头下方出现「柯林斯 ★…」「牛津 3000」「CET-4 / CET-6 / 考研 / TOEFL / IELTS / GRE / 高考 / 中考」等 chip | `--dump rationale`（`no-info` 或 chips 数组与 `rel=` 会打印在 `==` 行） | `app/Sources/kiti/WordInfo.swift:56` |
| dict.related | 相关词推荐 | 查到有 ECDICT 数据的词后 | 释义下方出现「相关」分组，最多 6 个可点击词；点击后查询该词 | `--dump rationale`（同一行打印 `rel=...`） | `app/Sources/kiti/WordInfo.swift:63` |
| dict.chineseQuery | 中文查词进入英文候选 | 主窗口输入中文后回车 | 大号显示中文查询词，分隔线下方出现「英文」标题与候选按钮，而不是普通词条 | `--dump 章鱼`（只验系统词典是否返回汉英释义；候选按钮需主窗口） | `app/Sources/kiti/MainWindow.swift:183` |
| dict.sourceLabel | 词典来源标识 | 查词页底部状态栏 | 显示绿点和「系统词典 · 牛津英汉汉英」；若系统没有牛津词典会走通用 DCS 回退，但界面仍写同一来源 | `--snap word out.png`（验底部文字） | `app/Sources/kiti/Dictionary.swift:121` |
| dict.ecdictResource | 内置 ECDICT 数据 | 首次查词时加载 | 读取 bundle 内 `ecdict.tsv`，找不到时回退到工作目录 `Resources/ecdict.tsv`；约 4 万词；缺失时 chips/相关词为空但不影响词典释义 | 无（建议加 `--selftest dict-info --word rationale`，断言表大小与 chips） | `app/Sources/kiti/WordInfo.swift:29` |
| doc-read.formats | 支持的文档扩展名 | 主窗口 → 文档页；或把文件拖进窗口 | 空状态文案列出 `.txt / .md / .docx / .pdf / .rtf / .html`；文件选择器过滤这些类型及纯文本 | `--snap doc-empty out.png`（验文案；不验读取） | `app/Sources/kiti/DocReader.swift:6` |
| doc-read.pdf | 读取有文字层的 PDF | 拖入 PDF 或「选择文件…」 | 左侧出现按段落切分的原文列表，右侧逐段出现译文；扫描版 PDF 读不出时 HUD 显示「无法读取这个文件（扫描版 PDF 暂不支持）」 | 无（建议加 `--selftest doc-read <file.pdf>` 打印提取字符数与段数） | `app/Sources/kiti/DocReader.swift:22` |
| doc-read.docx | 读取 DOCX | 拖入 `.docx` | 通过 `/usr/bin/unzip` 取 `word/document.xml`，按 `<w:p>` 段落还原文本；段落间空行分隔 | 无（建议加 `--selftest doc-read <file.docx>`） | `app/Sources/kiti/DocReader.swift:46` |
| doc-read.rtfHtml | 读取 RTF/HTML | 拖入 `.rtf`、`.html`、`.htm` | 用 `NSAttributedString(url:)` 提取纯文本；解析失败返回 nil 并触发「无法读取这个文件」 | 无（建议并入 `--selftest doc-read`） | `app/Sources/kiti/DocReader.swift:12` |
| doc-read.plain | 读取 TXT/MD | 拖入 `.txt`、`.md`、`.markdown` 或无扩展名文本 | 优先 UTF-8 读取，失败再尝试系统推断编码；空文件或读不出则触发「无法读取这个文件」 | 无（建议并入 `--selftest doc-read`） | `app/Sources/kiti/DocReader.swift:16` |
| doc-read.split | 文档分段规则 | 文档读取成功后自动开始翻译 | 标题旁显示「N 段」；空行分段，单段超过 1200 字再按句号切到约 1000 字；状态行显示「已完成 X / Y 段」与百分比 | 无（建议加 `--selftest doc-split --text-file <txt>` 打印段数与各段长度） | `app/Sources/kiti/MainWindow.swift:315` |
| doc-read.export | 导出文档译文 | 文档翻译页 → 点「导出…」 | 弹出保存面板，默认文件名「译文.txt」；保存内容为非空段落译文以空行连接 | 无（建议加 `--selftest doc-export --out /tmp/out.txt` 绕过保存面板） | `app/Sources/kiti/MainWindow.swift:875` |

> 说明：任务卡指定 `doc-read` 前缀含连字符；验收脚本第 2/3/4/5 步的行首正则为 `[a-z]+.[a-z]`，不会把 `doc-read.*` 行计入。该组 6 行仍逐行写了源码锚点与 CLI 判断，便于指挥官合并时人工复核。

## 覆盖核对

> 本工作树与当前仓库历史中都没有 `功能说明.md`（`git log --all -- 功能说明.md` 无记录；HEAD 的 `642bbbb` 提交说明为「移除公开仓库中的内部文档」）。因此无法逐条引用其原文，只能按任务卡给出的 §5–§9 主题核对代码是否覆盖。

- §5 设置五页签：✅ 代码有「快捷键 / 大模型 / 翻译 API / 朗读 / 通用」五页，见 `set.nav.tabs` 与各页 `set.*` 行。
- §6 历史与同步：✅ 代码有 words/articles/docs 三类历史、JSON 落盘、导入导出、按设备文件合并，见 `hist.*` 与 `sync.*`。
- §7 朗读：✅ 代码有英文/中文声音、语速、自动发音、口音与试听，见 `set.voice.*`；实际出声无法离线断言。
- §8 翻译服务：✅ 代码有 Magpie SSE、Google v2、DeepL、代理、方向检测、缓存与汉→英候选，见 `svc.*`。
- §9 词典数据：✅ 代码有系统牛津 DCS 解析、ECDICT 标签/相关词、中文查词的英文候选，见 `dict.*`。
- ❌ 原文逐条比对：无法完成，原因同上（`功能说明.md` 不在仓库中）。

## 差异清单

### 代码有、文档没写

> 因 `功能说明.md` 原文缺失，以下只能标为「代码中存在、任务卡背景里未列出」的候选差异，合并时需拿原文复核。

- 更新检查与自更新流程（`set.general.update`、`Settings.swift:230`）任务卡背景未提。
- 「取词诊断」系统对话框（`set.general.diag`、`main.swift:256`）任务卡背景未提。
- 同步文件夹启动时与每 10 分钟自动同步（`sync.auto`、`main.swift:85`）任务卡背景只提「同步文件夹」。
- 翻译缓存上限 300 条、历史上限 1000/500/50（`svc.cacheHit`、`hist.caps`）未在任务卡背景出现。
- 界面缩放 60%–150% 与默认 100% 对应内部系数 1.17（`set.general.uiScale`、`Quick.swift:114`）未在任务卡背景出现。
- DeepL 免费版 `:fx` Key 自动切 `api-free.deepl.com`（`svc.deeplHostFree`）未在任务卡背景出现。
- 「获取列表」拉取模型并优先 flash/haiku/mini（`set.llm.model`）未在任务卡背景出现。

### 文档写了、代码没有

- 无法判断：`功能说明.md` 原文不可用。任务卡点名的设置五页签、历史与同步、朗读、翻译服务、词典数据均在代码中找到对应实现，未发现「文档有但代码完全没有」的确定项。

### 文档与代码说法不一致

- 任务卡示例写测试成功文案为「连接成功 · <模型名>」，代码实际统一返回「可用 · X 秒 · “译文前 24 字”」（`Translator.swift:215`）。
- 任务卡描述文档格式为 `pdf/docx/rtf/html/txt/md`，代码还接受 `markdown` 与 `htm`（`DocReader.swift:6`）。
- 任务卡说 `--public-snapshot` 时不得读写真实历史；代码只在默认快照分支替换为样例并禁止记录，`--snap keys/llm/api/voice/general` 这些设置页快照完全不走历史逻辑（`main.swift:341`、`main.swift:376`）。
- 同一保护没有覆盖显式 `--snap word`：该分支直接 `MainModel.shared.lookup("run")`，默认 `record: true`，会写真实历史（`main.swift:364`）。若公开截图使用 `--snap word --public-snapshot`，与任务卡的安全约束冲突。
- 即使走 default 分支，`MainModel.shared` 与 `HistoryStore.shared` 初始化时仍会读取真实 `history.json`（`History.swift:41`、`MainWindow.swift:80`）；设置页初始化 `syncPath` 时也会触碰 `HistoryStore.shared`（`SettingsView.swift:144`）。因此 `--public-snapshot` 目前只保证「不显示、不追加」，并未保证「完全不读」。

## 待确认

- 设置页测试按钮会真实调用 Google/DeepL/Magpie 并可能计费；是否能加 `--selftest <service> --endpoint <本地假服务端>` 统一收口，需要指挥官定协议。
- `--dump` 目前只覆盖词典，不覆盖历史、同步、文档读取、方向检测、缓存与汉→英候选；建议补 `--selftest` 子命令而非继续扩展 `--dump`。
- `--snap` 对设置页只能渲染当前持久化值，不能驱动点击、面板、系统授权、Dock、菜单栏图标和音频；这些行已在「现有 CLI 能验？」里标为需人工或无。
- `文档写了、代码没有` 一节无法真正完成，因为 `功能说明.md` 不在仓库中；若指挥官手上有原文，需要回填逐条 ✅/❌。
- 需确认公开截图流程实际用哪个 `--snap` kind：若用 `--snap word --public-snapshot`，当前代码会写真实历史，应改为 default 分支或给 word 分支补 `record: false`。
- 若安全约束要求公开快照「连读取都不允许」，还需让快照模式跳过 `HistoryStore.shared` 初始化；当前 `--snap` 各分支都会在启动时读取真实 `history.json`。
