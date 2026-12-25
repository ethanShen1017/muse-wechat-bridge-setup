# muse-wechat-bridge-setup

把 Muse 个人 AI 助手接入微信的部署指南与自动化工作流：在微信里给机器人发消息，Muse 收到后回复；还能发餐食照片记饮食、发付款截图记账。

## 出处与致谢

桥本体是第三方开源项目 **[gfydfhcf/wechat-ilink-muse-bridge](https://github.com/gfydfhcf/wechat-ilink-muse-bridge)**（MIT 许可证），基于腾讯官方 iLink/ClawBot 协议。本仓库不包含、不冒充其源码，只记录我们的部署方式、包装脚本和工作流提示词。部署前请先读上游仓库的 `AGENTS.md` 与 `SECURITY.md`。

## 能力与边界

- 机器人只接收**发给机器人**的消息，无法读取你的主账号聊天记录、联系人或朋友圈。
- 扫码登录后绑定唯一主人账号，只有主人的消息会被处理。
- 支持文本、图片等媒体消息；登录会话可能过期，过期时需要重新扫码。

## 架构

```
微信 ──iLink 长轮询──> ilink-watch.sh (hook, 每 5 秒)
                         │ 新消息落盘 pending 队列
                         ▼
                    Muse worker agent
                         │ 认领批次 → 生成回复 → ilink.py send
                         ▼
                       微信
维护：ilink-dispatch.sh 每 2 分钟跑一次（keeper / 看门狗 / 提醒巡查等）
```

- 驱动方式：Muse hook（事件钩子），脚本长轮询拉消息，有消息才唤醒 agent。
- 可靠性：两段式拉取+提交、单实例锁、发送幂等键、告警状态机（token 过期、轮询失败、恢复通知）均由上游桥提供。
- 本仓库的 `scripts/` 是两个包装脚本示例，把环境变量（数据目录、客户端路径、状态目录）集中设置后调用上游脚本。

## 部署步骤（概要）

1. 克隆上游仓库，创建 Python venv 并安装其 `requirements.txt`。
2. 安全检查：确认代码只连接腾讯 iLink 与微信 CDN、凭据文件权限 0600、无混淆/动态执行代码。
3. 运行登录流程，用微信扫码并在微信内确认登录。
4. **先绑定主人再启动驱动**：运行 bind 命令，在时限内给机器人发任意一条消息完成绑定。
5. 把上游 `examples/muse-hook/` 的脚本部署到 hook 脚本目录，用本仓库 `scripts/` 的包装方式配置环境变量：
   - `ILINK_DATA_DIR`：桥数据目录（含 session.json 等凭据，务必保密）
   - `ILINK_CLIENT`：上游 `ilink.py` 路径
   - `ILINK_HOOK_STATE_DIR`：hook 状态目录
6. 创建 watch hook（约 5 秒轮询）与 dispatch 维护 hook（约 2 分钟），worker 提示词按上游 `AGENTS.md` 的契约编写：原子认领批次、合并连发消息、幂等发送、媒体处理、订阅/更新回复处理、告警上报。
7. 自检：运行上游 `ilink.py health`，再在微信发一条测试消息确认回复。

## 自动化工作流

见 `workflows/`：

- [饮食记录](workflows/nutrition-logging.md)：发餐食照片 → AI 估算营养 → 微信确认 → 记入饮食空间。
- [记账](workflows/bookkeeping.md)：发一句话或付款截图 → 解析金额/支付方式 → 记入记账空间。

## 安全说明

- `session.json` 是机器人登录凭据，`contacts.json`、二维码图片、pending 队列同样敏感：不要提交到任何仓库、不要分享。
- 不要在微信对话里批准新发送者；新增白名单只通过主聊天由主人确认。
- 上游自更新功能信任其 GitHub 发布账号（发布说明含哈希、无签名），更新前自行评估。
- 付款截图只截付款结果部分，避免带上银行卡号等信息。

## 许可证

本仓库文档与包装脚本为 MIT，见 [LICENSE](LICENSE)。桥本体版权归其作者，见上游仓库。
