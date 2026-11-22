# feature map · 入口层（菜单栏 / 快捷键 / 取词浮层 / 快速查询）草稿

> 生成方式：静态阅读源码，未运行应用。`?` 结尾表示未经运行验证的推断。
> ID 前缀：menubar / hotkey / popover / quick / hud / speech / perm
> 阅读范围：`app/Sources/kiti/main.swift`、`System.swift`、`Popover.swift`、`Quick.swift`；仅把 `Settings.swift` 的默认快捷键、`Theme.swift` 的按钮样式当作核对依据，主窗口与设置页功能不在此分片。

## 菜单栏与下拉菜单

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| menubar.icon.state | 菜单栏图标反映自动取词状态 | 启动后看菜单栏 lingo 图标 | 自动取词开启时显示模板图 `menubar.png`；关闭时同一图标变灰（`appearsDisabled`） | 无（建议加 `--snap menubar` 或 `--status-dump`） | `app/Sources/kiti/main.swift:188` |
| menubar.menu.header | 下拉菜单标题「lingo」 | 点菜单栏图标 → 菜单第一行「lingo」 | 首行出现不可点击的灰色「lingo」 | 无（建议加 `--menu-dump` 打印菜单项标题与 enabled 态） | `app/Sources/kiti/main.swift:213` |
| menubar.trust.warning | 未授权辅助功能警告项 | 未授权时点菜单栏图标 →「⚠︎ 未授权辅助功能，取词不可用 — 点此打开设置」 | 系统弹出辅助功能授权提示，并打开系统设置隐私页；授权后该菜单项消失 | 无（建议加 `--ax-status` 打印 `AXIsProcessTrusted`） | `app/Sources/kiti/main.swift:216` |
| menubar.autocatch.toggle | 开关自动取词 | 点菜单栏图标 →「自动取词」 | 菜单项勾选态翻转；图标由正常态变关闭态或反之；HUD「自动取词已开启 / 自动取词已关闭」；关闭时已显示浮层立即消失 | 无（建议加 `--menu-dump` 打印勾选态） | `app/Sources/kiti/main.swift:191` |
| menubar.main.open | 打开主窗口 | 点菜单栏图标 →「打开主窗口    ⌥␣」 | 主窗口出现并停在查词（dict）页 | 无（建议加 `--menu-dump` 打印菜单项） | `app/Sources/kiti/main.swift:276` |
| menubar.quick.open | 打开快速查询 | 点菜单栏图标 →「快速查询    ⌥Q」 | 屏幕上方出现无边框搜索框，占位文案「lingo，查询，翻译一句话」 | 无（建议加 `--snap quick`） | `app/Sources/kiti/main.swift:277` |
| menubar.clipboard.translate | 翻译剪贴板内容 | 点菜单栏图标 →「翻译剪贴板内容    ⌥⇧T」 | 鼠标位置弹出翻译浮层；剪贴板为空时只出现 HUD「剪贴板里没有文字」 | 无（建议加 `--clip <text>` 驱动 + `--snap poptrans`） | `app/Sources/kiti/main.swift:196` |
| menubar.doc.open | 打开文档翻译 | 点菜单栏图标 →「文档翻译…」 | 主窗口出现并切到文档页（拖放区/文档列表） | 无（建议加 `--menu-dump` 或 `--snap doc` 间接看页面） | `app/Sources/kiti/main.swift:279` |
| menubar.diag.open | 取词诊断 | 点菜单栏图标 →「取词诊断…」 | 弹出标题「取词诊断」的 NSAlert，正文含辅助功能授权、自动取词开关、鼠标监听、选句子自动翻译、最近 8 次划选手势；未授权时多一个「打开辅助功能设置」按钮 | 无（建议加 `--diag-dump` 输出同内容） | `app/Sources/kiti/main.swift:256` |
| menubar.settings.open | 打开设置 | 点菜单栏图标 →「设置…」 | 设置窗口出现 | 无（已有 `--snap keys/llm/api/voice/general` 可验设置页截图，但不能验“从菜单打开”） | `app/Sources/kiti/main.swift:280` |
| menubar.quit | 退出应用 | 点菜单栏图标 →「退出 lingo」 | 进程退出，菜单栏图标消失 | 需真人操作（退出进程） | `app/Sources/kiti/main.swift:229` |
| menubar.shortcut.hints | 菜单项右侧显示当前快捷键 | 打开下拉菜单 | 「自动取词」「打开主窗口」「快速查询」「翻译剪贴板内容」右侧分别显示当前绑定，如 `⌥D`、`⌥␣`、`⌥Q`、`⌥⇧T`；改键后同步 | 无（建议加 `--menu-dump` 打印 keyEquivalent） | `app/Sources/kiti/main.swift:237` |
| menubar.dock.reopen | 点 Dock 图标重开主窗口 | 主窗口关闭且 Dock 图标显示时，点 Dock 图标 | 主窗口重新出现 | 需真人操作（点 Dock） | `app/Sources/kiti/main.swift:92` |
| menubar.appmenu.about | 系统菜单「关于 lingo」 | 主窗口激活时 → 系统菜单「lingo」→「关于 lingo」 | macOS 关于面板显示 lingo 图标与版本 | 无（建议加 `--about-dump`） | `app/Sources/kiti/main.swift:117` |
| menubar.appmenu.settings | 系统菜单「设置…」 | 系统菜单「lingo」→「设置…    ⌘,」 | 设置窗口出现 | 无（同上，只能截设置页不能验菜单项） | `app/Sources/kiti/main.swift:119` |
| menubar.appmenu.hide | 系统菜单隐藏项 | 系统菜单「lingo」→「隐藏 lingo」「隐藏其他」「全部显示」 | lingo 窗口隐藏或恢复；「隐藏其他」后前台只剩 lingo | 需真人操作（看窗口可见性） | `app/Sources/kiti/main.swift:121` |
| menubar.file.doc | 文件菜单「文档翻译…」 | 系统菜单「文件」→「文档翻译…    ⌘O」 | 主窗口出现并切到文档页 | 无（建议加 `--menu-dump`） | `app/Sources/kiti/main.swift:128` |
| menubar.file.close | 文件菜单「关闭窗口」 | 系统菜单「文件」→「关闭窗口    ⌘W」 | 当前主窗口或设置窗口关闭 | 需真人操作（看窗口消失） | `app/Sources/kiti/main.swift:130` |
| menubar.edit.undo | 编辑菜单撤销/重做 | 系统菜单「编辑」→「撤销 / 重做」 | 当前文本输入框内容回退或恢复 | 需真人操作（需要先有输入焦点） | `app/Sources/kiti/main.swift:133` |
| menubar.edit.clipboard | 编辑菜单剪切/拷贝/粘贴/全选 | 系统菜单「编辑」→ 对应项 | 文本框内容被剪切、复制、粘贴或全选 | 需真人操作（需要先有输入焦点） | `app/Sources/kiti/main.swift:136` |
| menubar.lookup.modes | 查词与翻译菜单切换三种模式 | 系统菜单「查词与翻译」→「查词 ⌘1」「查句 ⌘2」「文档 ⌘3」 | 主窗口显示并切到对应页面 | 无（建议加 `--snap word/trans/doc` 只能分别截页面） | `app/Sources/kiti/main.swift:142` |
| menubar.lookup.focus | 查词与翻译菜单「查词…」 | 系统菜单「查词与翻译」→「查词…    ⌘L」 | 主窗口出现，输入框获得焦点（`focusTick` 增加） | 无（建议加 `--wintest` 扩展打印第一响应者） | `app/Sources/kiti/main.swift:163` |
| menubar.lookup.clip | 查词与翻译菜单「翻译剪贴板内容」 | 系统菜单「查词与翻译」→「翻译剪贴板内容    ⌘⇧T」 | 鼠标位置弹出翻译浮层，或 HUD「剪贴板里没有文字」 | 无（建议加 `--clip <text>`） | `app/Sources/kiti/main.swift:147` |
| menubar.lookup.speak | 查词与翻译菜单「朗读选中文字」 | 系统菜单「查词与翻译」→「朗读选中文字」 | 听到朗读；没有文字时 HUD「没有可朗读的文字」 | 需真人操作（听声音） | `app/Sources/kiti/main.swift:164` |
| menubar.lookup.autocatch | 查词与翻译菜单「自动取词」 | 系统菜单「查词与翻译」→「自动取词」 | 与菜单栏下拉项同一状态：勾选、图标、浮层同步变化 | 无（建议加 `--menu-dump`） | `app/Sources/kiti/main.swift:150` |
| menubar.window.minimize | 窗口菜单最小化/缩放 | 系统菜单「窗口」→「最小化 ⌘M」「缩放」 | 当前窗口最小化到 Dock 或最大化/还原 | 需真人操作（看窗口状态） | `app/Sources/kiti/main.swift:153` |
| menubar.window.main | 窗口菜单回到主窗口 | 系统菜单「窗口」→「lingo 主窗口    ⌘0」 | 主窗口出现并置于前台 | 需真人操作（看窗口） | `app/Sources/kiti/main.swift:156` |

## 全局快捷键

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| hotkey.autocatch | 开关自动取词 | 任意 App 中按 `⌥D` | HUD「自动取词已开启 / 自动取词已关闭」；菜单勾选态与图标同步；关闭时浮层消失 | 需真人操作（全局按键）；状态可用建议的 `--menu-dump` 间接验 | `app/Sources/kiti/main.swift:168` |
| hotkey.main | 打开主窗口 | 任意 App 中按 `⌥空格` | 主窗口出现并切到查词页 | 需真人操作（全局按键） | `app/Sources/kiti/main.swift:169` |
| hotkey.clipboard | 翻译剪贴板内容 | 任意 App 中按 `⌥⇧T` | 鼠标位置出现翻译浮层；剪贴板为空时 HUD「剪贴板里没有文字」 | 需真人操作（全局按键）；浮层可用 `--snap poptrans` 间接验 | `app/Sources/kiti/main.swift:170` |
| hotkey.speak | 朗读选中文字 | 任意 App 中按 `⌥S` | 听到选区朗读（读不到选区时回退读剪贴板）；都为空时 HUD「没有可朗读的文字」 | 需真人操作（听声音） | `app/Sources/kiti/main.swift:171` |
| hotkey.quick | 快速查询 | 任意 App 中按 `⌥Q` | 屏幕上方出现快速查询搜索框 | 需真人操作（全局按键）；建议加 `--snap quick` | `app/Sources/kiti/main.swift:172` |
| hotkey.customize | 设置里改键后即时重注册 | 设置 → 快捷键 → 改任一快捷键 | 旧组合键不再触发，新组合键立即生效，下拉菜单右侧提示同步更新 | 无（建议加 `--hotkey-dump` 打印 Carbon 注册结果） | `app/Sources/kiti/main.swift:20` |
| hotkey.zoom.in | 放大整个界面 | 应用窗口激活时按 `⌥＋`、`⌘＋` 或 `⌘⇧＋` | 所有 lingo 窗口按 `uiScale` 阶梯放大一级（60%…150%），窗口尺寸同步变化 | 无（建议加 `--scale-step +1` 后 `--snap`） | `app/Sources/kiti/main.swift:43` |
| hotkey.zoom.out | 缩小整个界面 | 应用窗口激活时按 `⌥－`、`⌘－` 或 `⌘⇧－` | 所有 lingo 窗口缩小一级，窗口尺寸同步变化 | 无（建议加 `--scale-step -1` 后 `--snap`） | `app/Sources/kiti/main.swift:44` |
| hotkey.zoom.reset | 恢复默认缩放 | 应用窗口激活时按 `⌥0` | `uiScale` 回到 100%（1.17），窗口回到默认大小 | 无（建议加 `--scale reset` 后 `--snap`） | `app/Sources/kiti/main.swift:45` |
| hotkey.return.capsule | 胶囊浮层时回车触发翻译 | 句子浮层显示「lingo 翻译」胶囊时按回车 | 胶囊切换成翻译形态并开始流式翻译；前台 App 不会收到这次回车 | 无（建议加 `--key return` 驱动浮层） | `app/Sources/kiti/Popover.swift:70` |
| hotkey.return.openmain | 单词卡/翻译浮层时回车进主窗口 | 单词卡或翻译浮层显示时按回车 | 主窗口打开对应词条或译文，浮层关闭 | 无（建议加 `--key return` 驱动浮层） | `app/Sources/kiti/Popover.swift:71`、`app/Sources/kiti/Popover.swift:72` |

## 取词浮层

### 触发与消失

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| popover.trigger.drag | 拖选文字触发取词 | 任意 App 中拖选超过 6pt 后松开鼠标 | 0.08s 后鼠标附近出现单词卡或翻译浮层 | 需真人操作（真实拖选）；浮层外观可用 `--snap popover` / `--snap poptrans` 验 | `app/Sources/kiti/System.swift:184` |
| popover.trigger.doubleclick | 双击选词触发取词 | 任意 App 中双击一个词 | 鼠标附近出现该词的单词卡 | 需真人操作（真实双击）；外观可用 `--snap popover` 验 | `app/Sources/kiti/System.swift:182` |
| popover.trigger.shiftclick | Shift+点击触发取词 | 任意 App 中 Shift+点击文字后松开 | 鼠标附近出现选区对应浮层 | 需真人操作（真实 Shift+点击） | `app/Sources/kiti/System.swift:183` |
| popover.trigger.ownwindow | lingo 主窗口内选词也触发 | 主窗口里双击单词或拖选短语/句子 | 鼠标位置出现同一套取词浮层 | 需真人操作（窗口内选择）；浮层外观可 `--snap popover` | `app/Sources/kiti/main.swift:64` |
| popover.trigger.blacklist | 黑名单 App 不弹浮层 | 前台 App 的 Bundle ID 在设置黑名单里时选词 | 不出现浮层；「取词诊断」里新增一条「在黑名单里，已忽略」 | 无（建议加 `--diag-dump` 查看最近手势） | `app/Sources/kiti/System.swift:188` |
| popover.trigger.filter | 过长或不含字母的选区被过滤 | 选中超过 3000 字或纯符号/数字后松开 | 不出现浮层；「取词诊断」记录「过长或不含字母」 | 无（建议加 `--diag-dump`） | `app/Sources/kiti/System.swift:193` |
| popover.trigger.autopickoff | 关闭自动取词时不弹浮层 | 先关「自动取词」，再在任意 App 选词 | 不出现浮层（快捷键与菜单仍可主动触发） | 无（建议加 `--menu-dump` 确认状态） | `app/Sources/kiti/main.swift:24` |
| popover.dismiss.outside | 点浮层外消失 | 浮层显示时点面板外任意位置 | 浮层立即消失 | 需真人操作（点击）；面板外观可用 `--snap popover` | `app/Sources/kiti/main.swift:28` |
| popover.dismiss.esc | 按 Esc 关闭浮层 | 浮层显示时按 `Esc` | 浮层立即消失（全局监视器不吞事件，前台 App 可能仍收到 Esc） | 需真人操作（按键） | `app/Sources/kiti/main.swift:33` |
| popover.dismiss.rightclick | 右键或其他鼠标键关闭浮层 | 浮层显示时按右键/中键 | 浮层立即消失 | 需真人操作（点击） | `app/Sources/kiti/System.swift:160` |
| popover.position | 浮层跟随鼠标并避让屏幕边缘 | 在屏幕底部附近选词 | 浮层默认出现在光标下方 14pt；下方空间不足时翻到光标上方；整体被推入屏幕可见区域 | 无（建议加 `--snap popover --mouse x,y`） | `app/Sources/kiti/Popover.swift:222` |

### 单词卡

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| popover.word.show | 判定为单词并显示单词卡 | 选中英文单词（≤41 字符）或中文（≤4 字） | 浮层显示词头、音标、释义；不出现翻译加载光标 | `--snap popover`（样例 rationale） | `app/Sources/kiti/Popover.swift:46` |
| popover.word.headword | 显示词头 | 单词卡顶部 | 出现放大的词头文字，如 `rationale` | `--snap popover` | `app/Sources/kiti/Popover.swift:335` |
| popover.word.phonetics | 显示美音/英音音标 | 词头下方 | 出现「美音」「英音」两行音标；没有音标时显示「暂无音标」 | `--snap popover` | `app/Sources/kiti/Popover.swift:556` |
| popover.word.speak.us | 朗读美音 | 点单词卡「美音」按钮 | 听到 en-US 发音（音色按设置） | 需真人操作（听声音） | `app/Sources/kiti/Popover.swift:542` |
| popover.word.speak.uk | 朗读英音 | 点单词卡「英音」按钮 | 听到 en-GB 发音 | 需真人操作（听声音） | `app/Sources/kiti/Popover.swift:543` |
| popover.word.senses | 显示释义列表 | 单词卡中部 | 最多 4 条「词性 + 英文释义 + 中文释义」，有例句时显示例句；词性用等宽字体 | `--snap popover`（间接内容可 `--dump rationale`） | `app/Sources/kiti/Popover.swift:342` |
| popover.word.chips | 显示 ECDICT 标签 | 词头下方 | 出现最多 2 个标签胶囊（如柯林斯星级、牛津 3000 等） | `--snap popover` | `app/Sources/kiti/Popover.swift:339` |
| popover.word.copy | 复制词条 | 点单词卡底栏复制按钮（悬停提示「复制」） | 剪贴板写入纯文本释义，屏幕顶部 HUD「已复制」 | 无（建议加 `--clipboard-read` 或 `--snap popover` 看按钮） | `app/Sources/kiti/Popover.swift:294` |
| popover.word.openmain | 在主窗口打开词条 | 点底栏「在主窗口打开（回车）」按钮 | 主窗口显示该词完整词条，浮层关闭 | 无（建议加 `--open-word rationale` 后 `--snap word`） | `app/Sources/kiti/Popover.swift:295` |
| popover.word.cardclick | 点击卡片进主窗口 | 点单词卡任意非按钮区域 | 主窗口显示该词完整词条，浮层关闭 | 无（建议加 `--click popover` 驱动） | `app/Sources/kiti/Popover.swift:360` |
| popover.word.dblclick | 浮层内双击单词继续查词 | 双击释义/例句里的英文单词 | 同一浮层原地换成新词的单词卡，并记入词语历史 | 无（建议加 `--click popover --word <text>`） | `app/Sources/kiti/Popover.swift:109` |
| popover.word.dictmiss | 浮层内双击的词词典没有 | 双击一个系统词典查不到的词 | 出现 HUD「词典里没有 “<词>”」，浮层保持原内容 | 无（建议加 `--click popover --word <text>`） | `app/Sources/kiti/Popover.swift:110` |
| popover.word.history | 单词卡自动记历史 | 每次出现单词卡 | 主窗口词语历史新增该词头（已存在不重复） | 无（建议加 `--history-dump`） | `app/Sources/kiti/Popover.swift:54` |
| popover.word.autospeak | 单词卡自动发音 | 设置里开启自动发音后选中单词 | 单词卡出现的同时听到词头发音 | 需真人操作（听声音） | `app/Sources/kiti/Popover.swift:55` |
| popover.word.missing | 无词条时的兜底卡片 | 选中系统词典没有的词 | 显示词头、文案「系统词典里没有这个词。」和主按钮「翻译这个词」 | 无（建议加 `--snap popover-missing`） | `app/Sources/kiti/Popover.swift:347` |
| popover.word.translatebtn | 无词条时转翻译 | 点「翻译这个词」 | 同一浮层切换成翻译形态并开始流式翻译 | 无（建议加 `--click popover --button translate`） | `app/Sources/kiti/Popover.swift:352` |

### 句子翻译胶囊与翻译形态

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| popover.capsule.show | 句子未开启自动翻译时先出胶囊 | 选中句子且「选中句子自动翻译」关闭 | 鼠标附近出现小胶囊，内容为鸟形图标 +「lingo 翻译」 | `--snap capsule` | `app/Sources/kiti/Popover.swift:324` |
| popover.capsule.click | 点击胶囊开始翻译 | 点「lingo 翻译」胶囊 | 胶囊展开成翻译浮层，先出现琥珀色加载光标 `▍` | 无（建议加 `--click capsule`） | `app/Sources/kiti/Popover.swift:321` |
| popover.capsule.start | 胶囊转翻译形态 | 胶囊被点击或回车触发 | `kind` 从 capsule 变 translate，开始请求翻译 | 无（建议加 `--snap poptrans` 只能验结果形态） | `app/Sources/kiti/Popover.swift:129` |
| popover.translate.show | 句子自动翻译 | 选中句子且「选中句子自动翻译」开启 | 浮层直接显示原文与加载光标，随后流式出现译文 | `--snap poptrans` | `app/Sources/kiti/Popover.swift:57` |
| popover.translate.loading | 翻译加载态 | 翻译请求刚发出 | 译文区域显示琥珀色竖线 `▍`，无错误条 | `--snap poptrans` 不含 loading 态；建议加 `--snap poploading` | `app/Sources/kiti/Popover.swift:394` |
| popover.translate.stream | 流式译文 | 翻译请求进行中 | 译文逐字增加，末尾带光标 `▍` | 无（建议加 `--snap popstream` 或假流式驱动） | `app/Sources/kiti/Popover.swift:397` |
| popover.translate.failed | 翻译失败警告条 | 翻译服务报错 | 浮层出现警告图标、标题（如「无法连接到翻译服务」）和详情文字 | `--snap poperror` | `app/Sources/kiti/Popover.swift:380` |
| popover.translate.retry | 重试翻译 | 失败态点「重试」 | 重新请求翻译，警告条消失并出现加载光标 | 无（建议加 `--click popover --button retry`） | `app/Sources/kiti/Popover.swift:415` |
| popover.translate.fallback | 使用备用服务 | 失败态且配置了其他服务，点「用备用服务」 | 重新请求翻译，底部服务名变成备用服务 | 无（建议加 `--click popover --button fallback`） | `app/Sources/kiti/Popover.swift:414` |
| popover.translate.swap | 切换翻译方向 | 点底栏方向胶囊（如「英 ⇄ 中」） | 方向胶囊两端文字互换，并立即重新翻译 | 无（建议加 `--click popover --button dir`） | `app/Sources/kiti/Popover.swift:133` |
| popover.translate.redo | 重新翻译（跳过缓存） | 点底栏「重新翻译」按钮 | 译文清空后重新流式出现；同样请求会真的重发 | 无（建议加 `--click popover --button redo`） | `app/Sources/kiti/Popover.swift:130` |
| popover.translate.openmain | 在主窗口打开译文 | 点底栏「在主窗口打开（回车）」 | 主窗口出现文章页，原文与译文带入，浮层关闭 | 无（建议加 `--snap trans` 只能验页面外观） | `app/Sources/kiti/Popover.swift:76` |
| popover.translate.speak.source | 朗读原文 | 点原文右侧喇叭（悬停提示「朗读原文」） | 听到原文朗读，语种自动判断 | 需真人操作（听声音） | `app/Sources/kiti/Popover.swift:377` |
| popover.translate.copy.source | 复制原文 | 点原文右侧复制按钮（悬停提示「复制原文」） | 剪贴板写入原文，HUD「已复制」 | 无（建议加 `--clipboard-read`） | `app/Sources/kiti/Popover.swift:377` |
| popover.translate.speak.output | 朗读译文 | 点译文下方喇叭（悬停提示「朗读译文」） | 听到译文朗读 | 需真人操作（听声音） | `app/Sources/kiti/Popover.swift:405` |
| popover.translate.copy.output | 复制译文 | 点译文下方复制按钮（悬停提示「复制译文」） | 剪贴板写入译文，HUD「已复制」 | 无（建议加 `--clipboard-read`） | `app/Sources/kiti/Popover.swift:405` |
| popover.translate.wordclick | 译文内双击单词查词 | 双击译文里的英文单词 | 浮层原地切换成该词单词卡，并记入词语历史 | 无（建议加 `--click popover --word <text>`） | `app/Sources/kiti/Popover.swift:399` |
| popover.translate.provider | 显示本次服务名 | 看翻译浮层底栏 | 出现当前服务名（Magpie 模型短名 / Google 翻译 / DeepL） | `--snap poptrans` | `app/Sources/kiti/Popover.swift:410` |
| popover.translate.articlehistory | 翻译完成后记文章历史 | 一次句子翻译成功结束 | 主窗口文章历史新增该原文/译文（按 id 取最新） | 无（建议加 `--history-dump`） | `app/Sources/kiti/Popover.swift:182` |

### 剪贴板翻译

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| popover.clipboard.show | 剪贴板翻译浮层 | 按 `⌥⇧T`，或菜单栏/系统菜单点「翻译剪贴板内容」 | 鼠标位置出现翻译形态浮层，原文为剪贴板内容 | 无（建议加 `--clip <text>` 驱动 + `--snap poptrans`） | `app/Sources/kiti/main.swift:200` |
| popover.clipboard.empty | 剪贴板为空提示 | 剪贴板没有文字时触发剪贴板翻译 | 只出现 HUD「剪贴板里没有文字」，不出现浮层 | 无（建议加 `--clip ""` 驱动） | `app/Sources/kiti/main.swift:198` |

## 快速查询面板

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| quick.open.hotkey | 快捷键打开快速查询 | 任意 App 中按 `⌥Q` | 屏幕上方出现 460×52 的无边框搜索框，输入框自动聚焦 | 需真人操作（全局按键）；建议加 `--snap quick` | `app/Sources/kiti/Quick.swift:38` |
| quick.open.menu | 从菜单打开快速查询 | 点菜单栏图标 →「快速查询    ⌥Q」 | 同上面板出现；`QuickQuery.show()` 不经过 toggle 的关闭分支 | 无（建议加 `--snap quick`） | `app/Sources/kiti/main.swift:277` |
| quick.panel.placeholder | 搜索框占位文案 | 快速查询面板出现时 | 输入框空时显示「lingo，查询，翻译一句话」 | 无（建议加 `--snap quick`） | `app/Sources/kiti/Quick.swift:17` |
| quick.panel.position | 面板停靠位置 | 打开快速查询 | 面板水平居中，垂直位于屏幕可见区域顶部向下约 30% 处（`maxY - height*0.3 - size.height`） | 无（建议加 `--snap quick` 并输出 frame） | `app/Sources/kiti/Quick.swift:51` |
| quick.preview.debounce | 停顿后自动预览翻译 | 在快速查询框输入文字并停顿 650ms | 面板下方出现翻译浮层，原文为输入内容 | 无（建议加 `--quick <text>` 驱动） | `app/Sources/kiti/Quick.swift:79` |
| quick.preview.empty | 清空输入关闭预览 | 删掉快速查询框里的全部文字 | 翻译浮层立即消失，搜索框保留 | 无（建议加 `--quick ""` 驱动） | `app/Sources/kiti/Quick.swift:73` |
| quick.commit.return | 回车提交查询 | 输入文字后按回车 | 快速查询面板关闭；浮层保留并启用回车（可再按回车进主窗口） | 无（建议加 `--quick <text> --key return`） | `app/Sources/kiti/Quick.swift:92` |
| quick.commit.empty | 空输入回车 | 搜索框为空时按回车 | 快速查询面板关闭，翻译浮层也关闭 | 无（建议加 `--quick "" --key return`） | `app/Sources/kiti/Quick.swift:98` |
| quick.dismiss.esc | Esc 关闭快速查询 | 快速查询面板显示时按 `Esc` | 面板与翻译浮层一起关闭 | 需真人操作（按键）；面板可用 `--snap quick` 验外观 | `app/Sources/kiti/Quick.swift:8` |
| quick.dismiss.resign | 面板失焦自动收起 | 点快速查询面板以外任意位置 | 搜索面板关闭，已产生的翻译浮层保留（`dismissPopover: false`） | 需真人操作（点击） | `app/Sources/kiti/Quick.swift:56` |
| quick.toggle | 再按一次快捷键收起 | 快速查询面板显示时再按 `⌥Q` | 面板与翻译浮层一起关闭 | 需真人操作（全局按键） | `app/Sources/kiti/Quick.swift:39` |
| quick.translate.only | 快速查询固定走翻译 | 在快速查询框输入一个英文单词 | 出现的仍是翻译浮层，不会出现系统词典单词卡 | 无（建议加 `--quick rationale` 后比对 `--snap quick`） | `app/Sources/kiti/Quick.swift:89` |
| quick.returnhook.reuse | 回车复用已预览译文 | 预览已出现后再按回车 | 不重复请求翻译；直接关闭搜索面板并给现有浮层启用回车进主窗口 | 无（建议加 `--quick <text> --key return --request-count`） | `app/Sources/kiti/Quick.swift:103` |

## HUD / 朗读 / 权限

### HUD

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| hud.autocatch | 自动取词开关提示 | 按 `⌥D` 或点菜单「自动取词」 | 屏幕顶部中间出现胶囊 HUD「自动取词已开启」或「自动取词已关闭」，约 1.4s 后淡出 | 无（建议加 `--snap hud --text "自动取词已开启"`） | `app/Sources/kiti/main.swift:193` |
| hud.trust | 授权成功提示 | 运行中在系统设置里勾选 lingo 的辅助功能 | 屏幕顶部出现「辅助功能已授权，取词已启用」，同时取词监听自动重启 | 无（建议加 `--snap hud --text ...`） | `app/Sources/kiti/main.swift:81` |
| hud.clipboard.empty | 剪贴板空提示 | 剪贴板为空时按 `⌥⇧T` | 屏幕顶部出现「剪贴板里没有文字」 | 无（建议加 `--snap hud --text ...`） | `app/Sources/kiti/main.swift:198` |
| hud.speech.empty | 无可朗读文字提示 | 没有选中文字且剪贴板为空时按 `⌥S` | 屏幕顶部出现「没有可朗读的文字」 | 无（建议加 `--snap hud --text ...`） | `app/Sources/kiti/main.swift:206` |
| hud.copy | 复制成功提示 | 点浮层任一复制按钮 | 屏幕顶部出现「已复制」 | 无（建议加 `--snap hud --text 已复制`） | `app/Sources/kiti/Popover.swift:431` |
| hud.dict.miss | 浮层内词典查不到提示 | 在浮层里双击一个词典没有的词 | 屏幕顶部出现「词典里没有 “<词>”」 | 无（建议加 `--snap hud --text ...`） | `app/Sources/kiti/Popover.swift:110` |
| hud.layout | HUD 显示位置与停留 | 任意 HUD 触发时 | 水平居中，距屏幕可见区域顶部 24pt，不可点击（`ignoresMouseEvents`），1.4s 后 0.25s 淡出 | 无（建议加 `--snap hud --text ...`） | `app/Sources/kiti/Popover.swift:523` |

### 朗读

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| speech.auto.lang | 按文字自动选语种 | 朗读选区、词头或译文时 | 中文用 zh-CN、日文用 ja-JP、韩文用 ko-KR、其余用 en-US | 需真人操作（听声音） | `app/Sources/kiti/System.swift:23` |
| speech.selection | 朗读选中文字 | 按 `⌥S` 或菜单「朗读选中文字」 | 优先朗读 AX 选区；读不到时模拟 `⌘C` 读剪贴板；都为空则 HUD | 需真人操作（听声音） | `app/Sources/kiti/main.swift:203` |
| speech.voice.pref | 使用设置里的语音 | 设置里选英文/中文语音后朗读 | 使用所选音色；未选时回退系统对应语言语音 | 需真人操作（听声音） | `app/Sources/kiti/System.swift:15` |
| speech.rate | 使用设置的语速 | 设置里调语速后朗读 | 朗读速度随设置变化（映射到 AVSpeechUtterance 0.25–0.7） | 需真人操作（听声音） | `app/Sources/kiti/System.swift:19` |
| speech.interrupt | 新朗读打断旧朗读 | 上一段还在朗读时触发新的朗读 | 旧朗读立即停止，只听到新内容 | 需真人操作（听声音） | `app/Sources/kiti/System.swift:13` |

### 辅助功能授权

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| perm.trust.launch | 启动时请求授权 | 首次启动 lingo | 系统弹出辅助功能授权提示（具体文案由 macOS 决定），设置里出现 lingo | 无（建议加 `--ax-status`） | `app/Sources/kiti/main.swift:36` |
| perm.trust.prompt | 触发系统授权面板 | 启动或点未授权警告项 | 调用 `AXIsProcessTrustedWithOptions`，系统设置「隐私与安全性 → 辅助功能」出现 lingo | 需真人操作（系统弹窗） | `app/Sources/kiti/System.swift:95` |
| perm.trust.poll | 运行中检测授权变化 | 授权后继续运行，每 1.5 秒轮询一次 | 授权状态从 false 变 true 后的下一次轮询触发后续动作（重启取词 + HUD） | 无（建议加 `--ax-status --watch`） | `app/Sources/kiti/main.swift:77` |
| perm.trust.restart | 授权后自动重启取词 | 运行中刚勾选辅助功能 | 不需要重启 App，取词监听重新启动，并出现 HUD「辅助功能已授权，取词已启用」 | 无（建议加 `--ax-status --watch`） | `app/Sources/kiti/main.swift:81` |
| perm.trust.settings | 跳到辅助功能设置页 | 点未授权警告项，或取词诊断里点「打开辅助功能设置」 | 系统设置打开到「隐私与安全性 → 辅助功能」 | 需真人操作（系统设置窗口） | `app/Sources/kiti/main.swift:254` |

## 覆盖核对

对照 `功能说明.md`（主项目 `/Users/admin/project/lingo/功能说明.md`）§1 §2 §3 §7 §10 逐条核对：

- §1 图标为单色模板图、自动取词关闭时换关闭态：✅ 代码存在（`main.swift:184-188`），但“模板图/关闭态”只能人眼或截图确认。
- §1 下拉菜单标题「kiti」：❌ 代码标题是「lingo」（`main.swift:213`）。
- §1 未授权辅助功能警告项：✅ 文案与行为一致（`main.swift:216`）。
- §1 自动取词、打开主窗口、翻译剪贴板内容、文档翻译…、设置…、退出：✅ 全部存在，但菜单在文档所列之外还多了「快速查询」「取词诊断…」（`main.swift:222`、`main.swift:225`）。
- §1 系统主菜单（编辑 / 查词与翻译 / 窗口）：✅ 存在；❌ 文档称模式名为「词语 / 文章 / 文档」，代码是「查词 / 查句 / 文档」（`main.swift:142-144`）。
- §1 系统主菜单还应有「查词… ⌘L」：✅ 存在（`main.swift:146`、`main.swift:163`）。
- §1 点 Dock 图标打开主窗口：✅ 存在（`main.swift:92`）。
- §2 四个全局快捷键（⌥D / ⌥空格 / ⌥⇧T / ⌥S）：✅ 全部存在（`main.swift:168-171`）。
- §2 「均可在设置里自定义」：✅ 改键后通过 `onShortcuts` 立即重注册（`main.swift:20`、`main.swift:166`）。
- §2 快速查询 `⌥Q`：❌ `功能说明.md` 的快捷键表未收录；README §默认快捷键有（`main.swift:172`、`Quick.swift:38`）。
- §3.1 任意 App 拖选 / 双击 / Shift+点击触发：✅ 存在（`System.swift:181-184`）。
- §3.1 黑名单、长度/字母过滤、自动取词关闭不弹：✅ 存在（`System.swift:188`、`System.swift:193`、`main.swift:24`）。
- §3.1 lingo 主窗口内选词同样触发：✅ 存在（`main.swift:55-67`）。
- §3.1 点外部 / Esc / 右键 / 其他鼠标键关闭：✅ 存在（`main.swift:28`、`main.swift:33`、`System.swift:160`）。
- §3.2 单词卡：查系统词典、词头、音标、美/英发音、释义 + 例句：✅ 存在（`Popover.swift:331-361`、`Popover.swift:534-562`）。
- §3.2 词典没有该词时「系统词典里没有这个词。」+「翻译这个词」：✅ 存在（`Popover.swift:347`、`Popover.swift:352`）。
- §3.2 释义内双击继续查词、并记历史：✅ 存在（`Popover.swift:109-115`、`Popover.swift:54`）。
- §3.2 点击卡片关闭浮层并进主窗口：✅ 存在（`Popover.swift:360`）。
- §3.2 复制、在主窗口打开：✅ 存在（`Popover.swift:294-295`）。
- §3.2 句子翻译：自动翻译开关、胶囊、回车触发、流式光标、方向/重译/朗读/复制/失败/备用服务：✅ 全部存在（`Popover.swift:57`、`Popover.swift:320-329`、`Popover.swift:373-425`）。
- §3.2 剪贴板翻译同翻译形态：✅ 存在（`main.swift:196-201`）。
- §3.3 自动检测方向、点方向胶囊手动反向：✅ 存在（`Popover.swift:132-135`、`Popover.swift:409`）。
- §7 系统语音、自动判断中/日/韩/英、单词美/英音、语速可调、新朗读打断旧的：✅ 全部存在（`System.swift:12-41`）。
- §10 HUD 为顶部短暂提示条且不可去掉：✅ 存在（`Popover.swift:505-531`）。
- §10 按钮按下态 `PressStyle`、深色模式跟随系统：✅ 存在（`Theme.swift:93`；`main.swift:320` 快照路径也显式设置 appearance）。
- §10 「设置窗口里不触发取词」：✅ 仅 `MainWindow.owns(e.window)` 的本地监视器（`main.swift:57`）。

## 差异清单

### 代码有、文档没写

- **快速查询整套功能**：`QuickPanel` / `QuickQuery` 搜索面板、`⌥Q` 全局快捷键、菜单栏「快速查询」项、650ms 停顿自动预览翻译、回车提交。`功能说明.md` §1 §2 完全没有；README 只写了 `⌥Q 快速查询`，没有描述面板行为。锚点：`app/Sources/kiti/Quick.swift:6`、`app/Sources/kiti/main.swift:222`、`app/Sources/kiti/main.swift:172`。
- **菜单栏「取词诊断…」**：会弹出包含授权、开关、鼠标监听、最近 8 次划选手势的 NSAlert；`功能说明.md` §1 未列。锚点：`app/Sources/kiti/main.swift:225`、`app/Sources/kiti/main.swift:256`。
- **系统主菜单「文件」和「lingo」**：`功能说明.md` §1 只列了编辑 / 查词与翻译 / 窗口，代码实际还有 lingo（关于/设置/隐藏/退出）和文件（文档翻译… ⌘O / 关闭窗口 ⌘W）。锚点：`app/Sources/kiti/main.swift:116-131`。
- **窗口缩放快捷键**：`⌥＋` / `⌥－` / `⌘＋` / `⌘－` 以及 `⌥0` 复位；`功能说明.md` 未提，README 只列了放大/缩小，没有 `⌥0`。锚点：`app/Sources/kiti/main.swift:38-48`。
- **回车键临时占用机制**：胶囊/翻译浮层期间会注册裸 Return 热键，浮层消失后释放；`功能说明.md` §3.2 只提“胶囊期间回车被临时占用”，未说明单词卡/翻译浮层回车会进主窗口。锚点：`app/Sources/kiti/System.swift:81-87`、`app/Sources/kiti/Popover.swift:68-74`。
- **快速查询固定走翻译**：即使输入单个单词也不会显示系统词典单词卡。锚点：`app/Sources/kiti/Quick.swift:89`。
- **菜单项右侧显示动态快捷键**：代码会按当前自定义快捷键生成，`⌥空格` 实际渲染为 `⌥␣`。锚点：`app/Sources/kiti/main.swift:233-250`。
- **HUD 全部文案**：自动取词开关、授权成功、剪贴板空、无可朗读文字、已复制、词典没词等，文档只给了示例。锚点：`app/Sources/kiti/main.swift:193`、`app/Sources/kiti/main.swift:81`、`app/Sources/kiti/Popover.swift:431`。

### 文档写了、代码没有

- 本轮未发现 `功能说明.md` §1 §2 §3 §7 §10 中承诺、但入口层代码完全缺失的入口；发现的问题主要是命名/顺序不一致和文档漏项，见上下两节。

### 文档与代码说法不一致

- **品牌名**：`功能说明.md` 写菜单标题「kiti」、退出「退出 kiti」；代码全部是「lingo」（`main.swift:213`、`main.swift:229`）。
- **下拉菜单顺序与项数**：文档列 8 项（自动取词→打开主窗口→翻译剪贴板→文档翻译→设置→退出）；代码在「打开主窗口」后插入「快速查询」，在「文档翻译…」后插入「取词诊断…」，共 10 项（`main.swift:220-230`）。
- **模式名称**：文档写系统菜单「词语 ⌘1 / 文章 ⌘2 / 文档 ⌘3」；代码标题是「查词 / 查句 / 文档」（`main.swift:142-144`）。
- **打开主窗口快捷键显示**：文档写 `⌥空格`；菜单实际通过 `Shortcut.display` 显示为 `⌥␣`（`main.swift:245-247`、`Settings.swift:14`）。
- **“三个界面”**：文档 §0 说三个界面（取词浮层、主窗口、设置窗口）；代码新增第四个独立界面「快速查询面板」（`Quick.swift:6`）。
- **单词判定**：文档 §3.2 说英文单词 ≤41 字符或中文 ≤4 字；代码对英文还限制首字符必须是字母、其余只能是字母/撇号/连字符（`Popover.swift:46-47`）。
- **剪贴板快捷键有两套**：全局快捷键 `⌥⇧T`（可自定义）与系统菜单固定 `⌘⇧T` 同时存在，均调用同一动作；文档分别提到但没有强调这是两个不同按键（`main.swift:147`、`main.swift:170`）。

## 待确认

- `--snap` 目前没有 `quick`、`hud`、`menubar`、`popover-missing`、`popstream` 这些 kind；下一步是否优先补 `--snap quick` 和 `--snap hud --text`？
- 快速查询的产品定义是“只翻译”还是“查词+翻译”？代码固定调用 `showTranslation`，与主窗口“单词优先查词典”的策略不同，需要确认是否有意为之。
- 菜单标题到底应保留旧名「kiti」还是统一为「lingo」？代码与 `功能说明.md` 目前冲突。
- 系统菜单「查句」是否应改名「文章」以和文档/主窗口模式名一致？
- 未授权辅助功能时，`SelectionReader.viaCopy` 的模拟 `⌘C` 是否也会失败（同样依赖辅助功能权限）？静态阅读无法确认，需要真机验证授权前后的取词诊断输出。
- `功能说明.md` 在主项目根目录，本 worktree（公开仓库快照）里没有该文件；合并分片时请确认以哪份文档作为基线。
