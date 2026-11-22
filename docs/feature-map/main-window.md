# feature map · 主窗口草稿

> 生成方式：静态阅读源码，未运行应用。`?` 结尾表示未经运行验证的推断。
> ID 前缀：main.side / main.input / main.dict / main.trans / main.doc / main.window
> 范围：只覆盖主窗口相关文件 `MainWindow.swift`、`OmniInput.swift`、`WordText.swift`；设置页、菜单栏、浮层本身的功能不在本分片。

## 窗口与外壳

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| main.window.open | 打开主窗口并置前 | 菜单「窗口 → lingo 主窗口」，或菜单栏「lingo 主窗口」 | 屏幕中央出现标题为 lingo 的窗口，左栏显示「查词 / 查句 / 文档」三段 | 部分（`--wintest` 只建窗口并打印红绿灯位置，不验置前） | `app/Sources/kiti/MainWindow.swift:402` |
| main.window.size.default | 默认窗口尺寸 780×520，按 uiScale 缩放并限制在屏幕 92% 内 | 首次打开主窗口 | 窗口内容区约为 780×520 乘当前缩放；`--scale 1.25` 时同比例放大 | 部分（`--snap … --scale N` 验视图缩放，不验 NSWindow 实际尺寸） | `app/Sources/kiti/MainWindow.swift:406` |
| main.window.size.min | 窗口最小尺寸 640×420 | 拖动窗口边角缩小到极限 | 窗口无法小于 640×420 乘缩放，继续拖不再变小 | 需真人操作（窗口缩放） | `app/Sources/kiti/MainWindow.swift:423` |
| main.window.size.remember | 记住窗口位置与尺寸 | 调整窗口大小后关闭再打开 | 重新打开时窗口回到上次保存的 frame；自动保存名是 `kitiMain2` | 需真人操作（窗口缩放后重开） | `app/Sources/kiti/MainWindow.swift:426` |
| main.window.drag.anywhere | 空白背景可拖动窗口 | 按住窗口空白处拖动 | 整个窗口跟随鼠标移动，不要求按住标题栏 | 需真人操作（鼠标拖动） | `app/Sources/kiti/MainWindow.swift:412` |
| main.window.titlebar | 透明标题栏与 56pt 红绿灯带 | 打开主窗口看左上角 | 标题文字隐藏，红、黄、绿三个按钮纵向居中于 56pt 高的标题带 | `--wintest` | `app/Sources/kiti/MainWindow.swift:390` |
| main.window.close.behavior | 关闭窗口默认继续留在菜单栏，设置可改为退出 | 点左上角红色关闭按钮 | 默认窗口消失但进程仍在菜单栏；打开「关闭主窗口时退出 lingo」后关闭即退出 | 需真人操作（关闭窗口并观察菜单栏） | `app/Sources/kiti/MainWindow.swift:427` |
| main.window.footer | 底栏状态点与服务来源 | 打开任意页面看窗口底部 | 左侧绿点 + 文案：查词页为「系统词典 · 牛津英汉汉英」，查句页为当前 provider 或模型短名，文档页另有「译文会缓存，重翻同一段不再消耗额度」 | `--snap word`、`--snap trans`、`--snap doc` | `app/Sources/kiti/MainWindow.swift:507` |
| main.window.scale | 整窗按 uiScale 缩放 | 设置里改界面缩放，或在快照命令加 `--scale N` | 同一界面在指定缩放下整体放大或缩小，最小尺寸同步乘缩放 | `--snap word --scale 1.25` | `app/Sources/kiti/MainWindow.swift:424` |

## 左栏与历史

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| main.side.tab.dict | 左栏三段切换：查词 | 点左栏「查词」 | 「查词」胶囊高亮，右侧内容切到词语页；底部计数变成「最近 N 词」 | `--snap word` | `app/Sources/kiti/MainWindow.swift:555` |
| main.side.tab.trans | 左栏三段切换：查句 | 点左栏「查句」 | 「查句」胶囊高亮，右侧内容切到文章页；底部计数变成「最近 N/500 篇」 | `--snap trans` | `app/Sources/kiti/MainWindow.swift:555` |
| main.side.tab.doc | 左栏三段切换：文档 | 点左栏「文档」 | 「文档」胶囊高亮，右侧内容切到文档页；底部计数变成「最近 N/50 份」 | `--snap doc-empty` | `app/Sources/kiti/MainWindow.swift:555` |
| main.side.day.group | 历史按天分组，标题带条数 | 查过多个词后看左栏 | 出现「今天 · M月d日」「昨天 · M月d日」或日期标题，标题右侧显示该组条数 | 部分（`--public-snapshot` 的样例日期固定，只验分组外形） | `app/Sources/kiti/MainWindow.swift:541` |
| main.side.day.collapse | 折叠或展开某一天 | 点日期分组行 | 该组行左侧箭头由下箭头变右箭头，组内条目隐藏；再点恢复 | 需真人操作（鼠标点击） | `app/Sources/kiti/MainWindow.swift:562` |
| main.side.row.restore.word | 点历史词恢复词条并高亮 | 查词页左栏点某条历史 | 右栏出现该词词条；左栏该行文字变强调色并带浅色底；底栏计数不变 | 需真人操作（鼠标点击历史行） | `app/Sources/kiti/MainWindow.swift:120` |
| main.side.row.restore.article | 点文章记录恢复原文与译文 | 查句页左栏点某条记录 | 右栏「原文」「译文」恢复为该条内容，方向胶囊显示当时方向，该历史行高亮 | 需真人操作（鼠标点击历史行） | `app/Sources/kiti/MainWindow.swift:256` |
| main.side.row.restore.doc | 点文档记录恢复文件名与分段 | 文档页左栏点某条记录 | 右栏出现原文件名、「N 段」、已有译文与每段状态胶囊；该历史行高亮 | 需真人操作（鼠标点击历史行） | `app/Sources/kiti/MainWindow.swift:261` |
| main.side.empty.dict | 查词页空态 | 清空历史后进入「查词」 | 左栏正文显示「还没有查过的词」 | 部分（`--snap doc-empty` 验同款左栏空态样式，查词文案需无历史） | `app/Sources/kiti/MainWindow.swift:586` |
| main.side.empty.trans | 查句页空态 | 没有文章历史时进入「查句」 | 左栏正文显示「还没有翻译过的文章」 | 部分（`--snap trans` 只写当前文章，不写历史，可看到空态） | `app/Sources/kiti/MainWindow.swift:587` |
| main.side.empty.doc | 文档页空态 | 没有文档历史时进入「文档」 | 左栏正文显示「还没有翻译过的文档」 | `--snap doc-empty` | `app/Sources/kiti/MainWindow.swift:587` |
| main.side.counter | 底栏计数 | 看左栏最底部 | 查词页「最近 N 词」；查句页「最近 N/500 篇」；文档页「最近 N/50 份」，N 随历史增减 | 部分（`--public-snapshot` 固定显示 4 个词，可验查词计数） | `app/Sources/kiti/MainWindow.swift:595` |
| main.side.settings.gear | 从左栏打开设置 | 点左栏右下角齿轮图标 | 打开设置窗口；主窗口本身不消失 | 需真人操作（鼠标点击齿轮） | `app/Sources/kiti/MainWindow.swift:598` |
| main.side.history.cap | 历史数量上限与去重 | 连续查词或翻译超过上限 | 词最多 1000 条、文章 500 篇、文档 50 份；重复查同一个词不会新增行，也不改变原位置 | 无（建议加 `--dump-history` 打印各列表条数与键） | `app/Sources/kiti/MainWindow.swift:88` |
| main.side.history.clear | 清空当前分类历史 | 未找到界面入口 | 仅内部状态变化，无界面证据；`clearHistory` 已实现但主窗口没有按钮调用 | 无（建议先补 UI，或加 `--clear-history dict`） | `app/Sources/kiti/MainWindow.swift:131` |

## 万能输入框路由

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| main.input.placeholder | 输入框空态占位文案 | 输入框为空且未聚焦 | 输入框内灰字显示「输入单词或句子，回车；也可以把文件拖进来」 | `--snap doc-empty` | `app/Sources/kiti/MainWindow.swift:618` |
| main.input.autogrow | 输入框自动增高 | 在输入框输入多行文字 | 输入框由 2 行高度起随内容增高，最多到 6 行后内部滚动 | 需真人操作（键盘输入多行） | `app/Sources/kiti/OmniInput.swift:91` |
| main.input.submit.return | Return 提交输入 | 在输入框输入内容后按 Return | 按路由结果切到词语页或文章页或文档页，输入内容被消费或留在框内 | 需真人操作（键盘） | `app/Sources/kiti/OmniInput.swift:9` |
| main.input.newline.shiftreturn | Shift+Return 插入换行 | 在输入框按 Shift+Return | 光标换到下一行，不触发提交 | 需真人操作（键盘） | `app/Sources/kiti/OmniInput.swift:10` |
| main.input.clear | 清除输入 | 输入框有内容时点右侧圆形叉号 | 输入框立刻变空并重新显示占位文案 | 需真人操作（鼠标点击） | `app/Sources/kiti/MainWindow.swift:621` |
| main.input.route.file.drag | 把文件拖进输入框自动进文档页 | 把 `a.md` 拖到顶部输入框后松手 | 左栏切到「文档」高亮；右栏出现文件名、段数、「已完成 0 / Y 段」与进度条 | 需真人操作（拖放）；静态样子可用 `--snap doc` | `app/Sources/kiti/OmniInput.swift:26` |
| main.input.route.file.window | 把文件拖到主窗口任意处自动进文档页 | 把 `a.md` 拖到主窗口内容区后松手 | 拖入时整窗出现虚线高亮边框；松手后同「拖进输入框」的结果 | 需真人操作（拖放与高亮观察）；静态样子可用 `--snap doc` | `app/Sources/kiti/MainWindow.swift:521` |
| main.input.route.file.path | 输入文件绝对路径回车 | 输入 `/Users/…/a.md` 后按 Return | 若路径存在且不含换行，切到文档页并开始翻译；输入框清空 | 无（建议加 `--open <path>` 直接走同一 handleFile） | `app/Sources/kiti/MainWindow.swift:160` |
| main.input.route.word | 短词或短语回车进查词 | 输入 `rationale` 后按 Return | 切到查词页，右栏出现词头 `rationale`、音标与释义；左栏新增一条标题为 `rationale` 的记录并高亮 | `--snap word`、`--dump rationale` | `app/Sources/kiti/MainWindow.swift:172` |
| main.input.route.sentence | 句子或段落回车进查句并自动翻译 | 输入 `The committee wants a clear rationale.` 后按 Return | 切到查句页，右栏出现「原文」与「译文」，译文随流式输出增长 | `--snap trans`（只验静态原文/译文，不验自动触发） | `app/Sources/kiti/MainWindow.swift:174` |
| main.input.route.cjk | 中文短词进词语页候选 | 输入 `章鱼` 后按 Return | 切到查词页，显示大字「章鱼」、「英文」小标题，以及一排英文候选胶囊 | `--snap zh` | `app/Sources/kiti/MainWindow.swift:181` |
| main.input.route.english.3words | 英文不超过 3 个词算查词 | 输入 `give up` 后按 Return | 进入查词页并尝试查词条，而不是文章页 | 部分（`--dump` 可验词条，不验路由阈值） | `app/Sources/kiti/MainWindow.swift:154` |
| main.input.route.punctuation | 含句读且长度大于 2 的文本按文章处理 | 输入 `Hello, world` 后按 Return | 进入查句页并开始翻译；以 `.` 结尾的字符串仍按查词处理 | 无（建议加 `--route <text>` 打印 dict/trans/doc 判定） | `app/Sources/kiti/MainWindow.swift:152` |
| main.input.route.file.exists | 斜杠开头但文件不存在时不进文档页 | 输入 `/no/such/file.md` 后按 Return | 不切文档页，按普通文本继续走查词或翻译路由 | 无（建议加 `--route <text>`） | `app/Sources/kiti/MainWindow.swift:160` |
| main.input.focus.menu | 菜单「查词…」聚焦输入框 | 按菜单「查词与翻译 → 查词…」的快捷键，或从菜单点选 | 主窗口出现、切到查词页、焦点落入顶部输入框，可直接打字 | 需真人操作（菜单或键盘快捷键） | `app/Sources/kiti/main.swift:163` |
| main.input.paste.file | 剪贴板只有文件 URL 时粘贴进文档 | 在 Finder 复制文件，点输入框按 Command+V | 不走文本粘贴，而是切到文档页并开始翻译该文件 | 需真人操作（系统剪贴板与键盘） | `app/Sources/kiti/OmniInput.swift:30` |
| main.input.back | 后退到上一个查过的词 | 点输入框左侧左箭头 | 右栏回到上一个词条，左栏对应历史行高亮；输入框文字同步为该词 | 需真人操作（鼠标点击后退） | `app/Sources/kiti/MainWindow.swift:146` |
| main.input.forward | 前进到下一个词 | 后退后点左箭头右侧的右箭头 | 右栏回到被后退掉的词条，左栏对应行重新高亮 | 需真人操作（鼠标点击前进） | `app/Sources/kiti/MainWindow.swift:147` |
| main.input.back.disabled | 无可后退或前进时按钮置灰 | 刚打开窗口看输入框左侧两个箭头 | 左箭头与右箭头均为 35% 透明度且不可点；有历史后恢复不透明 | `--snap word`（初始栈为空时可看到置灰状态） | `app/Sources/kiti/MainWindow.swift:613` |

## 词语页

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| main.dict.empty | 查词页空态 | 打开主窗口且未查过词 | 右栏居中显示「查一个词」和「在上面输入单词或中文，回车查询。」 | `--snap empty`（未知 kind 走 default 查词空态） | `app/Sources/kiti/MainWindow.swift:711` |
| main.dict.entry.en | 英文词条主体 | 输入 `run` 按 Return | 右栏出现词头 `run`、音标行、词性标签、至少 1 条释义 | `--snap word`、`--dump run` | `app/Sources/kiti/MainWindow.swift:672` |
| main.dict.phonetic | 美音与英音音标 | 查一个有条目的英文词 | 词头下方显示「美音」与「英音」标签及各自音标，可点发音按钮 | `--snap word` | `app/Sources/kiti/MainWindow.swift:678` |
| main.dict.senses | 释义列表最多显示 14 条 | 查 `run` | 释义区按词性分组，显示 gloss、中文释义与例句，最多 14 条义项 | `--snap word` | `app/Sources/kiti/MainWindow.swift:685` |
| main.dict.senses.overflow | 释义超过 14 条时的提示 | 查一个义项很多的词 | 释义列表底部出现「还有 N 条义项，可在系统“词典”App 中查看。」 | `--snap word`（仅当该词义项超过 14 条） | `app/Sources/kiti/MainWindow.swift:686` |
| main.dict.copy | 复制词头、音标和全部释义 | 点词头右侧复制图标 | 系统剪贴板得到多行文本：首行词头，其次音标，随后逐条释义；屏幕出现「已复制」提示 | 需真人操作（剪贴板）；`--dump run` 可对照内容来源 | `app/Sources/kiti/MainWindow.swift:676` |
| main.dict.related | 相关词胶囊跳查 | 查一个带相关词的条目，点「相关」下的胶囊 | 右栏切换到该相关词的词条，输入框文字变为该词，左栏新增或高亮对应历史 | 需真人操作（鼠标点击胶囊） | `app/Sources/kiti/MainWindow.swift:694` |
| main.dict.zh.head | 中文查询页头 | 输入 `章鱼` 按 Return | 右栏显示大字「章鱼」、分隔线和小标题「英文」 | `--snap zh` | `app/Sources/kiti/MainWindow.swift:643` |
| main.dict.zh.candidates | 中文到英文候选胶囊 | 输入 `章鱼` 按 Return | 右栏出现最多 8 个英文候选胶囊，下方提示「点一个英文词，查看它的词条」 | 部分（`--snap zh` 可能停在加载态或候选态，取决于词典与网络） | `app/Sources/kiti/MainWindow.swift:660` |
| main.dict.zh.loading | 候选加载态 | 输入一个系统词典查不到的中文词 | 右栏候选区显示「正在查找…」 | 需真人操作（或 `--snap zh` 抓瞬时态，不稳定） | `app/Sources/kiti/MainWindow.swift:658` |
| main.dict.zh.fail | 中文候选失败提示 | 断网后输入一个系统词典查不到的中文词 | 右栏出现警告图标和失败标题、说明文字，不再显示候选胶囊 | 无（建议加 `--snap zh-error` 固定失败态） | `app/Sources/kiti/MainWindow.swift:647` |
| main.dict.zh.pick | 点英文候选查看词条 | 中文候选出现后点其中一个胶囊 | 右栏切换为该英文词条，显示词头、音标和释义；输入框变为该英文词 | 需真人操作（鼠标点击候选） | `app/Sources/kiti/MainWindow.swift:662` |
| main.dict.notfound | 词典查不到时的提示与转翻译 | 输入一个系统词典没有的词按 Return | 右栏显示「系统词典里没有“该词”」「可以把它交给翻译服务。」和主按钮「翻译这个词」 | 无（建议加 `--snap word-miss` 固定未命中态） | `app/Sources/kiti/MainWindow.swift:705` |
| main.dict.notfound.translate | 从查词未命中转文章翻译 | 点「翻译这个词」 | 切到查句页，原文填入刚才的词，并开始翻译 | 需真人操作（鼠标点击按钮） | `app/Sources/kiti/MainWindow.swift:708` |
| main.dict.autospeak | 查词自动发音 | 设置开启自动发音后查一个英文词 | 听到系统朗读该词；界面上没有额外证据 | 需真人操作（听声音） | `app/Sources/kiti/MainWindow.swift:193` |
| main.dict.peek | 双击释义中的英文词弹出浮层 | 双击释义或例句里的英文词 | 鼠标旁出现该词的浮层词条；主窗口保持当前词条 | 无（`WordTextView` 未实现双击识别，见「差异清单」） | `app/Sources/kiti/MainWindow.swift:685` |

## 文章页

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| main.trans.empty | 文章页空态 | 进入「查句」且没有当前文章 | 右栏居中显示「翻译文章」和「在上面输入一句话或一段文字，回车翻译。」 | 无（建议加 `--snap trans-empty`） | `app/Sources/kiti/MainWindow.swift:739` |
| main.trans.source | 原文区与字数 | 输入句子回车，或点历史文章 | 右栏上方出现「原文」、字数「N 字」、原文文字，以及朗读和复制图标 | `--snap trans` | `app/Sources/kiti/MainWindow.swift:745` |
| main.trans.speak.src | 朗读原文 | 点原文行右侧喇叭图标 | 系统朗读原文；界面上无额外状态变化 | 需真人操作（听声音） | `app/Sources/kiti/MainWindow.swift:749` |
| main.trans.copy.src | 复制原文 | 点原文行右侧复制图标 | 剪贴板得到完整原文，屏幕出现「已复制」提示 | 需真人操作（剪贴板） | `app/Sources/kiti/MainWindow.swift:750` |
| main.trans.dir.pill | 显示并切换翻译方向 | 点译文行右侧方向胶囊 | 胶囊文案在「英语 → 中文」与「中文 → 英语」间切换，译文按新方向重新请求 | 需真人操作（鼠标点击胶囊） | `app/Sources/kiti/MainWindow.swift:758` |
| main.trans.redo | 重新翻译并跳过缓存 | 点译文行右侧环形箭头「重新翻译」 | 译文先清空，随后重新流式出现；同一段文本会再次请求服务 | 需真人操作（鼠标点击图标） | `app/Sources/kiti/MainWindow.swift:759` |
| main.trans.stream | 流式显示译文与光标 | 提交一段文章后观察译文区 | 译文文字逐步增长，末尾出现琥珀色方块光标「▍」，完成后光标消失 | 无（建议加 `--snap trans-stream` 固定 streaming 态） | `app/Sources/kiti/MainWindow.swift:775` |
| main.trans.fail | 翻译失败卡片 | 断网或接口报错后翻译 | 译文区显示警告图标、失败标题和详情，而不是译文 | `--snap trans-error` | `app/Sources/kiti/MainWindow.swift:764` |
| main.trans.speak.out | 朗读译文 | 点译文行右侧喇叭图标 | 系统朗读译文；界面上无额外状态变化 | 需真人操作（听声音） | `app/Sources/kiti/MainWindow.swift:760` |
| main.trans.copy.out | 复制译文 | 点译文行右侧复制图标 | 剪贴板得到完整译文，屏幕出现「已复制」提示 | 需真人操作（剪贴板） | `app/Sources/kiti/MainWindow.swift:761` |
| main.trans.autosave | 翻译完成后自动保存到查句历史 | 成功翻译一段新文章 | 左栏查句列表顶部新增一条标题为原文首行的记录；底部计数加一 | 无（建议加 `--dump-history` 或完成态快照） | `app/Sources/kiti/MainWindow.swift:96` |
| main.trans.restore | 点历史文章恢复 | 在查句历史中点击旧记录 | 右栏原文、译文、方向都恢复；当前记录高亮；不会重新请求翻译 | 需真人操作（鼠标点击历史行） | `app/Sources/kiti/MainWindow.swift:256` |
| main.trans.peek | 双击原文或译文中的英文词查词 | 双击原文或译文里的英文词 | 鼠标旁出现该词浮层，主窗口文章内容不变 | 无（`WordTextView` 未实现双击识别，见「差异清单」） | `app/Sources/kiti/MainWindow.swift:752` |

## 文档页

| ID | 功能 | 到达路径 | 成功长什么样（可观测） | 现有 CLI 能验？ | 源码锚点 |
|---|---|---|---|---|---|
| main.doc.empty | 文档页空态与格式说明 | 进入「文档」且未选文件 | 右栏居中显示文件图标、「翻译文档」、支持的扩展名说明和「选择文件…」按钮 | `--snap doc-empty` | `app/Sources/kiti/MainWindow.swift:794` |
| main.doc.pick | 选择文件翻译 | 点「选择文件…」并在文件面板选文件 | 文件面板只列 txt/md/markdown/rtf/docx/pdf/html/htm 与纯文本；选中后进入翻译界面并开始分段 | 需真人操作（系统文件选择面板）；`--snap doc` 验界面 | `app/Sources/kiti/MainWindow.swift:870` |
| main.doc.header | 文档页头部文件名与段数 | 文档开始翻译后看内容区顶部 | 显示文件图标、文件名、「N 段」 | `--snap doc` | `app/Sources/kiti/MainWindow.swift:800` |
| main.doc.dir.pill | 切换文档翻译方向 | 点文档头部下方方向胶囊 | 胶囊文案在「英语 → 中文」与「中文 → 英语」间切换，并锁定方向 | 需真人操作（鼠标点击）；`--snap doc` 验胶囊外形 | `app/Sources/kiti/MainWindow.swift:808` |
| main.doc.cancel | 取消文档翻译 | 翻译进行中点「取消」 | 翻译按钮恢复为「重新翻译」；排队和翻译中的段落状态胶囊回到「排队」；已完成的译文保留 | 需真人操作（点击取消并观察状态胶囊） | `app/Sources/kiti/MainWindow.swift:810` |
| main.doc.redo | 重新翻译整篇文档 | 点「重新翻译」，或翻译中看按钮为「翻译中…」 | 翻译中按钮文案为「翻译中…」且不可点；点「重新翻译」后分段重新执行，状态胶囊从「排队」变「翻译中」再变「完成」 | 需真人操作（鼠标点击按钮） | `app/Sources/kiti/MainWindow.swift:811` |
| main.doc.export | 导出译文 | 有译文后点「导出…」并保存 | 保存面板默认文件名「译文.txt」；保存后目标路径出现 UTF-8 文本，段落之间空行分隔 | 需真人操作（保存面板与文件检查） | `app/Sources/kiti/MainWindow.swift:876` |
| main.doc.export.disabled | 无译文时导出禁用 | 文档还没产生任何译文时看「导出…」 | 按钮 45% 透明且不可点 | 部分（`--snap doc` 只看有译文时可用；空译文需真人造态） | `app/Sources/kiti/MainWindow.swift:812` |
| main.doc.progress | 完成段数、进度条与百分比 | 文档翻译过程中看进度行 | 显示「已完成 X / Y 段」；蓝色进度条按 X/Y 填充；右侧百分比数字同步变化 | `--snap doc`（固定 5 段中 2 段完成，显示 40%） | `app/Sources/kiti/MainWindow.swift:816` |
| main.doc.seg.status | 每段的排队、翻译中、完成、失败状态胶囊 | 看左栏「原文段落」列表右侧 | 每段一行，行尾胶囊依次为灰「排队」、黄「翻译中」、绿「完成」、红「失败」 | `--snap doc`、`--snap doc-error` | `app/Sources/kiti/MainWindow.swift:833` |
| main.doc.seg.fail.isolated | 单段失败只影响该段 | 让某一段请求失败，其余正常 | 失败段胶囊为红「失败」，右栏该段译文为「〔失败〕详情」；其余段仍显示「完成」与正常译文 | `--snap doc-error` | `app/Sources/kiti/MainWindow.swift:361` |
| main.doc.right | 右栏按段显示译文 | 文档翻译过程中看右栏 | 右栏标题「译文」，已有译文按段落依次出现；无译文时显示「译文会在这里按段落出现。」 | `--snap doc` | `app/Sources/kiti/MainWindow.swift:849` |
| main.doc.concurrent | 分段并发翻译 | 选一个多段文档开始翻译 | 同时最多 3 段显示「翻译中」，其余保持「排队」；完成的段陆续变「完成」 | 无（建议加 `--dump-doc-run` 打印每段状态变化序列） | `app/Sources/kiti/MainWindow.swift:354` |
| main.doc.split | 文档分段规则 | 选一个含空行或超长段落的文件 | 按空行切段；单段超过 1200 字时按句号继续切到约 1000 字以内；左栏段数与规则一致 | 无（建议加 `--dump-split <path>` 打印分段结果） | `app/Sources/kiti/MainWindow.swift:315` |
| main.doc.read.fail | 文件读取失败提示 | 拖入扫描版 PDF 或不可读文件 | 屏幕出现提示「无法读取这个文件（扫描版 PDF 暂不支持）」，不进入文档页 | 无（建议加 `--open <bad.pdf>` 走同一 loadDoc） | `app/Sources/kiti/MainWindow.swift:309` |
| main.doc.autosave | 文档译文自动存历史 | 文档产生至少一段译文后结束或取消 | 左栏文档列表顶部出现该文件名记录；底部计数加一；重开能恢复 | 无（建议加 `--dump-history`） | `app/Sources/kiti/MainWindow.swift:106` |
| main.doc.restore | 点历史文档恢复 | 在文档历史中点击旧记录 | 右栏恢复文件名与所有段落；有译文的段显示「完成」，失败段显示「失败」，空译文段显示「排队」 | 需真人操作（鼠标点击历史行） | `app/Sources/kiti/MainWindow.swift:261` |
| main.doc.cache.hint | 文档页缓存说明 | 文档页看窗口底栏右侧 | 显示「译文会缓存，重翻同一段不再消耗额度」 | `--snap doc` | `app/Sources/kiti/MainWindow.swift:513` |

## 覆盖核对

> 本工作区没有任务卡所称的 `功能说明.md` 与 `架构.md`；`git ls-tree 642bbbb^` 也只列到 README 与 release 文档，说明这两份内部文档已从公开仓库移除。因此无法按 §4.1–4.6 做逐条 ✅/❌，下面用任务卡列出的主窗口功能点与 README 公开描述做替代核对。

| 种子功能点 | 对应 ID | 状态 |
|---|---|---|
| 4.1 左栏三段切换 | main.side.tab.dict、main.side.tab.trans、main.side.tab.doc | ✅ 代码与快照 kind 可对上 |
| 4.2 按天分组历史、折叠、恢复、空态、上限 | main.side.day.group、main.side.day.collapse、main.side.row.restore.*、main.side.empty.*、main.side.history.cap | ✅ 全部找到实现；清空入口缺失另列 |
| 4.3 万能输入框与分流 | main.input.route.* | ✅ 四条分流规则均在 `isWordLike` 与 `submit` 中 |
| 4.4 词语页 | main.dict.* | ✅ 英文词条、中文候选、未命中、空态都有实现 |
| 4.5 文章页 | main.trans.* | ✅ 流式、方向、重译、朗读、复制、失败、存历史都有实现 |
| 4.6 文档页 | main.doc.* | ✅ 选择、分段并发、进度、取消、导出、状态胶囊、失败隔离、存历史都有实现 |
| README「继续双击查词」 | main.dict.peek、main.trans.peek | ❌ 主窗口的 `WordTextView.onWord` 已接出但未识别双击，见差异清单 |

## 差异清单

### 代码有、文档没写

- 主窗口没有任何「清空历史」按钮，但 `MainModel.clearHistory` 已实现，属于只有代码没有入口的死功能（`MainWindow.swift:131`）。
- `SideColumn.todayKey` 已定义但未参与界面逻辑（`MainWindow.swift:549`）。
- 文档页失败段落用字符串前缀 `〔失败〕` 反推历史状态，属于实现细节，公开文档没有说明（`MainWindow.swift:267`）。
- 主窗口拖放高亮是整窗 dashed 边框，而不是仅输入框高亮；README 只笼统写「拖入文件」，没有描述这个视觉反馈（`MainWindow.swift:521`）。

### 文档写了、代码没有

- `功能说明.md` 与 `架构.md` 不在当前仓库，无法核对其中是否写了主窗口细节；这是本次覆盖最大的信息缺口。
- README 写「继续双击查词」，浮层侧有 `lookupWord` 实现，但主窗口复用同一套 `WordText` 时只设置了 `onWord` 回调，`WordTextView` 没有 `mouseDown` 或双击手势实现，因此主窗口内双击英文词不会触发 `peek`（`WordText.swift:5`、`MainWindow.swift:685`）。
- 代码里没有为主窗口提供「查词未命中」与「中文候选失败」的固定快照 kind，手册若声称这些状态可复现，与现状不符（`main.swift:367`）。

### 文档与代码说法不一致

- README 说支持「txt、md、docx、有文字层的 PDF、rtf 和 html」；代码实际还接受 `markdown` 与 `htm` 两个扩展名，文档列少了（`DocReader.swift:6`）。
- README 说关闭窗口默认继续取词；代码确实默认不退出，但只有设置项 `quitOnClose` 为真时才 `NSApp.terminate`，文档没有提这个开关的默认值来源（`MainWindow.swift:427`）。
- 任务卡示例把「拖入文件」锚到 `MainWindow.swift:300`，实际拖放入口在 `onDrop` 与 `OmniInput.performDragOperation`，`:300` 附近是 `recordArticle` 区域，示例行号不准确（`MainWindow.swift:521`）。

## 待确认

- `--snap zh` 的候选结果依赖本机词典与翻译服务；快照时可能停在「正在查找…」，因此不能把它当作稳定断言。
- 主窗口双击取词是设计意图还是遗漏？`WordRun` 与 `onWord` 都留了接口，但没有事件入口，需要产品确认是否本轮要实现。
- `clearHistory` 没有 UI，是否由设置页或其他入口调用？当前全仓搜索只有定义处，没有调用点。
- 文档段失败检测依赖译文以 `〔失败〕` 开头；如果翻译服务本身返回同样前缀的正常文本，会被误判为失败（`MainWindow.swift:267`）。
- 窗口尺寸记忆使用 `setFrameAutosaveName`，但没有显式处理多屏拔插；跨屏恢复是否符合预期需要真机验证（`MainWindow.swift:426`）。
