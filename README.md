# dsh-worktable（个人维护分支）

> 这是 [Aisland-SJL/dsh-worktable](https://github.com/Aisland-SJL/dsh-worktable) v0.6.0 的个人定制分支。
> 基于上游**发布产物**（`lib/`）修改，不是从源码重新构建的版本。原项目 MIT 许可，版权归原作者。

## 为什么要fork

上游把几处行为写死了，我这边需要不同的默认值。改动只有三处，全部在 `lib/client.js`：

| # | 改动 | 位置 | 原因 |
|---|---|---|---|
| 1 | 绑定对话列表隐藏宿主不可见的会话 | `fetchSessionGroups()` | 上游只过滤归档与子代理，不检查 `blank`；导致下拉里出现点开是空、侧边栏也没有的“幽灵条目”，且空白会话的标题会回落成文件夹名，跟项目同名，极易误认 |
| 2 | 控制室可以收起对话窗 | `splitStore` / 工具栏 | 分栏引擎默认恒占右侧 340px 对话列，控制室被挤得很窄；现在控制室可把对话列压到 0 宽，工作区占满 |
| 3 | 控制室默认收起对话窗 | `splitStore.open()` | 每次进入控制室都从收起态开始，需要时点工具栏 `▢` 展开（仅本次有效） |

### 细节

**1. 可见性过滤**

宿主对会话是否可见有明确规则（`dsh-client-ui-workspace` 的 `sessionVisible`）：`blank && id !== 当前` 就隐藏。插件的选择器没有跟随，于是在“绑定对话”里列出了所有列表都看不到的空白会话。现在统一按宿主的规则过滤：

```js
const listed = (sid) =>
  !archived.includes(sid) && !subKids.has(sid) &&
  byId[sid] !== undefined &&
  !(byId[sid]?.blank === true && sid !== current)
```

**2. 收起对话窗**

- 只对 `wt-console` 布局放开最小对话宽（280 → 0），其他项目布局完全不受影响（最小 240 照旧）
- 展开/收起走工具栏按钮：`▢` 隐藏 → `▣` 显示
- 实现依赖引擎既有几何：`chatW = 0` 时 `marginLeft = colW`，官方会话视图被推出可视区，内容区拿到 `colW - chatW = colW`

**3. 默认收起**

`open()` 在派生窗格宽度之前强制 `chatW = 0`，并让“无保存宽度”分支跳过控制室，所以每次打开都是收起态，不依赖 localStorage。

## 安装

本仓库：**https://github.com/qiukrkr/dsh-myworktable**

```bash
# 从本仓库安装（替换掉插件市场的同名插件）
dsh plugin --profile desktop remove dsh-worktable
dsh plugin --profile desktop add "https://github.com/qiukrkr/dsh-myworktable/archive/refs/heads/main.tar.gz"
```

或者用打包产物（推荐，`dsh plugin add` 能直接吃 tgz）：

```bash
npm pack                       # 产出 dsh-worktable-0.6.1.tgz
dsh plugin --profile desktop add ./dsh-worktable-0.6.1.tgz
```

> 装之前先把插件市场的同名版本卸掉，两者 `name` 与模块 id 相同（`dsh-worktable`），不能并存。

## 目录结构

```
lib/client.js     客户端 bundle（含全部定制改动，宿主直接加载）
lib/index.js      服务端 bundle
patches/          相对上游 v0.6.0 发布产物的 unified diff
dsh.plugin.json   插件标识
cordis.patch.yml  服务端插件加载
README.upstream.md  上游原始说明
```

**为什么不含 `src/`**：上游 npm 发布物只有 `lib/`，源码在它的仓库 `01_content/src/` 下。这里保留的是“能直接运行且已验证”的产物，避免出现“源码未同步、重新构建把改动冲掉”的陷阱。想改源码的话，按文末方法操作。

## 升级上游

上游发新版时，不要直接覆盖，按这个顺序来：

```bash
# 1. 取上游新版产物
npm pack dsh-worktable@<新版本>   # 或从上游 release 下载 tgz
tar xzf dsh-worktable-<版本>.tgz

# 2. 看我的补丁能不能干净打上
cd package && patch -p1 --dry-run < ../../patches/0001-personal-changes.patch

# 3. 能打就真打，然后核对三处改动仍生效
patch -p1 < ../../patches/0001-personal-changes.patch
```

补丁是相对 v0.6.0 的，上游若改动了同一区域会冲突——冲突时按补丁里的意图手工合，别硬塞。

## 已知边界

- 本分支只保证在 **DSH Desktop 0.2.2-rc.5 / macOS arm64** 上跑通，与上游一致的兼容范围之外未验证
- 收起对话窗后，宿主自身的会话头部（对话/轨迹/记忆那几个 tab）可能仍占着一行，属于引擎只对内容区做 margin 的遗留表现
- `dsh.worktable.*` 的 localStorage 数据（项目、布局、绑定）与上游版本互通，切回原版不会丢

## 许可

MIT，见 `LICENSE`（原作者的版权声明保留）。本分支的修改同样以 MIT 发布。
