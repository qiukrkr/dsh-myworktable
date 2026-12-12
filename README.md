# dsh-worktable（个人维护分支）

> 基于 [Aisland-SJL/dsh-worktable](https://github.com/Aisland-SJL/dsh-worktable) v0.6.0 的个人定制分支。
> 原项目 MIT 许可，版权归原作者；本分支的修改同样以 MIT 发布。
> 本仓库：**https://github.com/qiukrkr/dsh-myworktable**

## 改了什么

三处行为改动，源码与产物同步：

| # | 改动 | 源码位置 |
|---|---|---|
| 1 | 绑定对话列表按宿主可见性过滤：隐藏非当前打开的空白会话、缺失摘要的会话与空分组 | `src/client/index.tsx` `fetchSessionGroups()` |
| 2 | 可收起右侧对话窗（最小宽度放到 0），工具栏新增 `▢ / ▣` 按钮 | `src/client/split.tsx` |
| 3 | **所有布局默认收起**，且展开宽度按整列宽度的固定比例（`CHAT_RATIO = 0.45`）计算，随窗口/全屏等比缩放 | `src/client/split.tsx` |

### 1. 为什么过滤空白会话

宿主对“会话是否可见”有明确规则（`dsh-client-ui-workspace` 的 `sessionVisible`）：`blank && id !== 当前` 即隐藏。上游选择器只过滤了归档与子代理，于是“绑定对话”里会出现点开是空、侧边栏也找不到的条目；而空白会话没有标题，`displayTitle` 会回落到文件夹名，看起来跟项目同名，极易误认。

现在统一按宿主规则过滤：

```ts
const listed = (sid: string): boolean => {
  if (archivedSet.has(sid) || subKids.has(sid)) return false
  const s = byId[sid]
  if (s === undefined) return false
  return !(s.blank === true && sid !== current)
}
```

### 2. 为什么能“收起对话窗”

分栏引擎把对话窗当不变量（上游 `split.tsx` 注释：“对话窗恒在右侧”），8 个布局预设都带它。所以这里不是删掉对话窗，而是把它的宽度压到 0：引擎既有几何会在 `chatW = 0` 时算出 `marginLeft = colW`，官方会话视图被推出可视区，内容区拿到 `colW - 0 = colW`。

所有布局的最小宽度都在 `open()` 时归一到 0，因此收起对任何项目都成立；拖拽或点按钮即可重新拉出。

展开后的宽度不再用固定 px，而是 `整列宽 × 0.45`（`CHAT_RATIO`）：1200px 列 → 540px，1600px 列 → 720px。改比例只需动 `src/client/split.tsx` 顶部那个常量，然后 `npm run build`。

### 3. 默认收起

`open()` 在派生窗格宽度之前强制 `chatW = 0`，因此**每次打开任何项目都是收起态**（控制室与普通项目一致）；点工具栏 `▣` 展开只在本次有效。

## 目录结构

```
src/                源码（TypeScript / TSX，和上游 01_content/src 同源）
template/           服务端内联模板（dshell.css / dshell.html）
build.mjs           esbuild 构建：src → lib
lib/                构建产物（宿主直接加载，随仓库提交）
patches/            0001=产物级 diff，0002=源码级 diff（均相对上游 v0.6.0）
dsh.plugin.json     插件标识
cordis.patch.yml    服务端插件加载
README.upstream.md  上游原始说明
```

## 构建

```bash
npm install      # 只装构建期依赖：esbuild / markdown-it / highlight.js / xterm
npm run build    # 重新生成 lib/index.js 与 lib/client.js（含 .map）
npm run check    # 产物语法检查
```

`lib/` 随仓库提交，是因为宿主直接从仓库/发布包加载它——和上游的做法一致。改源码后记得重新 `npm run build` 并一并提交，否则装出去的还是旧产物。

## 安装

```bash
# 先卸掉插件市场的同名版本（两者 name 与模块 id 都是 dsh-worktable，不能并存）
dsh plugin --profile desktop remove dsh-worktable

# 再从本仓库的 Release 安装（用带版本号的地址）
dsh plugin --profile desktop add "https://github.com/qiukrkr/dsh-myworktable/releases/download/v0.6.3/dsh-worktable.tgz"
```

> 升级时务必换版本号：pnpm 按 spec 字符串缓存，`releases/latest/download/...` 这种地址在内容变化后仍然判定为“already up to date”，不会真的重装。

升级上游时用 `patches/0002-source-changes.patch` 对齐新源码，别再对产物打补丁。

## 已知边界

- 仅验证于 **DSH Desktop 0.2.2-rc.5 / macOS arm64**，与上游声明的兼容范围之外未验证
- 收起对话窗后，宿主自身的会话头部（对话/轨迹/记忆几个 tab）仍占一行——引擎只对内容区做 margin，这是既有表现
- `dsh.worktable.*` 的 localStorage 数据（项目、布局、绑定）与上游版本互通，切回原版不会丢

## 许可

MIT，见 `LICENSE`（原作者版权声明保留）。
