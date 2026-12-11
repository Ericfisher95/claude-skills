---
name: history-video-workflow
description: >-
  Use when creating, revising, or checking progress on the user's 9:16 vertical
  popular-science or historical explainer videos (Douyin/TikTok), including new
  geological series episodes (Permian/Triassic/Jurassic/Cretaceous). Enforces
  UP-style Research -> Copywriting -> Storyboard, dual visual tracks (Track A:
  Kurzgesagt-neon x Hunzhi-comic 100% code-animated cartoon with 18 continuous
  camera beats & fixed era mascot; Track B: Dark Museum oil painting + Jimeng
  I2V slots), free Edge TTS audio-driven timing, 10-12 frame review wall gate,
  and FFmpeg -14 LUFS delivery. v2 standard: word-level TTS cues (cue.at
  beat+keyword), A/B beats, dual-suspense callbacks, pattern interrupts at
  30%/60%, dynamic HUD, no recap outro, keyword-pinned SFX with sidechain
  ducking.
---

# History & Science Vertical Video Workflow (9:16 Douyin / TikTok)

默认工作目录：`C:\Users\accou\.gemini\antigravity\scratch\history-shorts-studio`
本地实时制片看板：`http://127.0.0.1:8765`（`python scripts/monitor_server.py`）

## 核心原则（必须遵守）
1. **UP 主三段式前期冻结**：每集必先做 **Research（权威论文/机构核查）→ Copywriting（口语化）→ Storyboard（高密度分镜）**，用户确认蓝图后再写代码或生成素材。
2. **双画风轨道并存（互不覆盖，按需选用）**：
   - **路线 A · 混搭卡通全程动态流（默认主推，0 生图配额）**：**Kurzgesagt 深色霓虹高级配色 × 混知粗墨线幽默表情**。黄金时长 `60–70s` = **6 大连续世界长卷 × 每幕 3 拍 = 18 拍（每 10 秒 3 场景）**；长集 10 幕×30 拍，均拍 ~4.2s，目标 2:05–2:15。
     - **零硬切规范**：幕内用虚拟摄像机 `viewBox`（俯冲、横摇、仰摇、钻入气泡变形、太空拉远、舞台平移）一镜到底，并结合远/中/近三层景深视差；幕间用 5 种自然转场（大树叶擦除、雨滴涟漪、高速甩镜、火山灰浪、金光扩散）覆盖切换点。
     - **固定时代导游 IP**：每时代配置一只固定卡通导游（如三叠纪 = 戴红领巾小始盗龙 **鲍勃 BOB**），具备双腿交替真奔跑、挥手、口型开合、表情切换与吐槽气泡。
     - **前 2 秒视觉钩子**：第 `0–2.2s` 弹出高辨识度 Q 弹大字问题标题卡，提升抖音/TikTok 前 3 秒完播率。
   - **路线 B · 暗黑自然史博物馆油画 + 即梦/Vidu I2V 混合流（保留复用）**：暗黑油画插画 + 3–4 个高潮镜头放 `public/clips/<ep>/<shotId>.mp4` 智能槽位 + Remotion 科学原理动画。
3. **10–12 帧审片墙先审后渲（省 Token 闸门）**：
   - 渲染全片 MP4 前，先运行 `python scripts/export_review_stills.py <CompId> <epId> --count 12 --wall-ep <tabId>` 导出关键帧到 Markdown 审片文档与本地看板审片墙。
   - 用户点名改某几帧时，仅改对应镜头并运行 `--only 4,7` 局部重出预览；全部通过后再渲染整片。
4. **声音驱动精确拍点 & 音效规范**：
   - 免费 **Edge TTS**（`zh-CN-YunjianNeural`，快节奏 `+10% ~ +14%`）运行 `python scripts/generate_tts.py episodes/<ep>.json` 自动输出音频与精确时间轴 `src/data/<ep>-timing.json`。
   - 摄像机拍点优先直接读取 `timing.json` 每句台词的真实 `startSec`（实现声画毫秒级咬合），并按需叠加转场拟音 SFX（`public/sfx/`）与 `-20dB ~ -22dB` 自动闪避 BGM（`assets/bgm.mp3`）。
   - 严格遵守 `1080×1920` 安全区：顶留 `150px`、底留 `400px`、右留 `160px`，高亮字幕固定在 Y `1210–1420px`。
5. **Windows 环境避坑与校验**：
   - PowerShell 统一使用 `npm.cmd` / `npx.cmd`（避免 `.ps1` 执行策略拦截）；FFmpeg 支持 WinGet 目录自动回退。
   - 渲染前必跑 `npm.cmd run typecheck`（退出码 `0`）；渲染后必跑 `python scripts/finalize_video.py` 做 `-14 LUFS` 响度标准化、`+faststart` 与 `ffprobe` 参数校验。
   - 关键节点同步更新 `episodes/pipeline-state.json`，确保实时看板自动刷新。

## Claude + Antigravity 协同分工（严格按 `WORKFLOW_SPLIT.md` 执行）
《地球大重启》系列每集（`epXX`）严格按项目根目录 `WORKFLOW_SPLIT.md` 执行分工与交接：

- **Antigravity 负责**：
  1. 联网查证权威资料，写出《科学事实底稿》`episodes/epXX-research.md`（单页事实表：`事实｜数值｜来源｜可信度`）。
  2. 对照底稿复核 `episodes/epXX-bob.json`，科学硬伤/数字/来源问题写入 `episodes/epXX-factcheck.md`（只写问题，每条一行 `幕号｜秒数｜现象｜建议`）。
  3. 运行 `python scripts/generate_tts.py episodes/epXX-bob.json` 生成配音和词级时间轴（超时 60–75s 报告 Claude 压缩，不自行删句）。
  4. 渲染低清预览 `out/epXX-v2-preview.mp4`，生成联系表并按自检清单逐帧检查（含 `freezedetect` 1.5s 静止检测），问题写入 `episodes/epXX-review-notes.md`（最多 15 条，不贴图给 Claude；全部无问题只写一行 `无问题，可出审片墙`）。
  5. 导出 12 帧审片墙（`export_review_stills.py`）并更新看板 `http://127.0.0.1:8765`。
  6. 审片通过后：运行 `build_sfx_bed.py`（注：`build_sfx_bed_v2.py` 仅限 EP02）+ `npm.cmd run typecheck` + `npx.cmd remotion render` + `finalize_video.py` 交付 `-14 LUFS` 终版 MP4。
- **Claude 负责**：写台词与 6 幕 18 拍 `episodes/epXX-bob.json`、写 `src/v2/epXXActs*.tsx` 六幕动画代码，并按 `review-notes.md` / `factcheck.md` 修改。
- **两条硬边界（必须遵守）**：
  1. **绝不修改** `src/v2/` 和 `src/*BobV2.tsx` 里的动画代码，也**绝不修改**台词；发现问题写进 `episodes/epXX-review-notes.md` 或 `episodes/epXX-factcheck.md` 交回 Claude 修改。
  2. **每完成一步**，必须在 `episodes/pipeline-state.json` 的 `note` 字段写入一句当前状态。

## v2 标准（2026-12 起默认，源自 EP02 v2：Gemini 剧本 × Claude 工程）

### 剧本层
1. **前 0.5s 高潮闪现 & 去自我介绍**：`0.0–0.5s` 直接闪现高潮元素（如沸海+氧气骤降 / 金皇冠悬在 1m 与 5m 之间），砍掉“大家好我是鲍勃”式自我介绍，把导游身份揉进动作吐槽。
2. **双悬念闭环**：开头抛出悬念 A 与悬念 B，后文用台词**点名回收**（如“回到开头的悬念——”“开头那只波斯特鳄”），视觉配合“问号锁咔嚓解开”。
3. **节奏打断点（Pattern Interrupt）**：在约 **30% 与 60%** 处做色调/情绪骤变（暗紫惊悚、极暗深海警报、低机位枯萎、脚底撕裂剧震）。
4. **A/B 双拍点 & 说到即看到（VO-Sync）**：每拍拆 A-beat（主运镜）+ B-beat（关键词 ±1.5s 联动二级动作），消灭 `>4s` 静态死区。
5. **去 PPT 化**：全片采用三层景深（前景遮挡 + 中景表演 + 远景地貌），用物理隐喻（蒸笼锅盖、熔岩裂谷海水倒灌）替代文字方块/色块。
6. **动态 HUD**：顶部距今/气温/含氧量随剧情关键词实时跳变，灾难节点触发闪红警报。
7. **收尾防划走**：删掉“记住三要素”式说教复盘，改为高动能闭环 + 视觉变形高潮 + 具名下集悬念（带具体数字，如“含氧量飙到 26%”），1 秒内切入预告。
8. **高点击标题与节奏压缩**：标题突出冲突+数字；统一云健 `+14%`，EP01 压至 `2:05–2:15`（均拍 ~4.2s），EP02 均拍 ~3.5s。
9. **科学底线不变**：严格保留已核查权威论文与博物馆数据，不新增未经核实的数据。

### 工程层
- **(a) 剧本 JSON 规范**：每句必须带 `beatId`（如 `"B01"`），代码与音效中引用的关键词一律按**口播读法**写（如 `"五米"` 而非 `"5 米"`）。
- **(b) 词级时间轴**：`scripts/generate_tts.py` 开启 Edge TTS `WordBoundary`，输出含 `words: [{t, s}]` 的词级 `timing.json`。
- **(c) 画面驱动与外壳复用**：统一使用 `src/v2/core.tsx` 的 `makeCue`（`cue.at(beat, kw)`）/ `camAt` / `Layer`，新集基于 `BobShowV2`（`src/TriassicBobV2.tsx`）外壳仅编写 `acts` + `HUD_KEYS` + `badge` + `wipes`，角色脚底统一落在 `GROUND = 1180`。
- **(d) 关键词音效与侧链闪避**：参考 `scripts/build_sfx_bed_v2.py` 编写 `<EP>_CUES` 表把拟音钉在关键词出声点，并用 FFmpeg `sidechaincompress` 让音效轨对人声自动侧链闪避（BGM 整体压低 `×0.7`）。
- **(e) 审片墙重点抽查**：12 帧审片墙必抽 **B01 开场钩子、30%/60% 打断点、悬念回收拍、收尾变形拍**，核验去 PPT 化与安全区。
- **(f) 交付校验标准**：`-14 LUFS` 响度标准化、峰值 `≤ -1.5 dBFS`、静态死区为 `0`（无 `>4s` 静态画面）。
- **(g) 备份与隔离**：覆盖 `timing.json` 前先备份到 `episodes/_v1_backup/`，并注意旧 Composition 是否与新集共用同一 timing 文件。
