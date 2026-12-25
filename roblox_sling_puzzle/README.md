# 弹弓训练场（Roblox Studio 原型）

这是一个原创的单人弹弓物理解谜原型，不包含《Angry Birds》的角色、美术或关卡。

## 在 Roblox Studio 中运行

1. 在 Roblox Studio 创建一个新的 Baseplate 体验。
2. 在 `ServerScriptService` 新建 `Script`，将 `SlingPuzzleServer.server.lua` 的内容粘贴进去。
3. 在 `StarterPlayer > StarterPlayerScripts` 新建 `LocalScript`，将 `SlingPuzzleClient.client.lua` 的内容粘贴进去。
4. 点击 **Play**。

## 操作

- 在弹弓附近按住鼠标左键并拖动瞄准，松开鼠标发射。
- 每轮最多发射 3 次；击碎木块可获得分数。
- 点击右下角“重新开始”会重置全场目标和分数。

服务器脚本会生成场地、弹弓、目标和 RemoteEvents；客户端脚本负责瞄准交互、HUD 与发射请求。
