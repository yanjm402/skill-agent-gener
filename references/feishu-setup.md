# Feishu App Setup Guide for Agent Generator

Each OpenClaw Agent needs its own Feishu enterprise app to receive and send messages independently.

## Step 1: Create a New Feishu Enterprise App

1. Go to [Feishu Open Platform](https://open.feishu.cn/)
2. Click "Create Enterprise" (创建企业) if you don't have one
3. Click "Create App" (创建应用)
4. Choose "Custom App" (自定义应用)
5. Fill in basic information:
   - **App Name**: Match your agent role (e.g., "Customer Service Bot", "Coding Assistant")
   - **App Icon**: Upload an appropriate icon
   - **Description**: Brief description of the agent's purpose

## Step 2: Get App Credentials

1. In the app management console, go to "Credentials" (凭证与基础信息)
2. Find:
   - **App ID** (应用 ID): Starts with `cli_` (e.g., `cli_xxxx_main`)
   - **App Secret** (应用 Secret): Click "View" to reveal
3. **Important**: Save both values securely - you'll need them for agent creation

## Step 3: Configure Permissions

1. Go to "Permissions" (权限管理)
2. Add required permissions:
   - **Send messages as bot**: `im:message`
   - **Read user info**: `contact:user`
   - **Send private messages**: `im:chat`
3. Click "Apply" (申请) and wait for approval (usually instant for basic permissions)

## Step 4: Configure Event Subscriptions (Optional)

If you want the agent to receive real-time messages:

1. Go to "Event Subscriptions" (事件订阅)
2. Enable "Enable Events" (启用事件)
3. Add events:
   - `im.message.receive_v1` - Receive messages
   - `im.chat.update_v1` - Chat updates
4. Configure request URL (if using HTTP mode):
   - For WebSocket mode (default), this is not needed
5. Click "Save" and verify with the verification token

## Step 5: Publish the App

1. Go to "Version Management" (版本管理)
2. Click "Submit for Review" (提交审核)
3. Fill in the version description
4. Wait for approval (usually quick for internal apps)
5. Once approved, click "Publish" (发布)

## Step 6: Add the Bot to Chats

### For Direct Messages:
1. Open Feishu
2. Search for your bot by name
3. Start a conversation - messages will be routed to your agent

### For Group Chats:
1. Open the group chat
2. Click "Add Member" (添加成员)
3. Search for your bot and add it
4. The bot will receive messages according to group policy settings

## Step 7: Test the Connection

1. Send a test message to the bot in Feishu
2. Check OpenClaw logs: `~/.openclaw/logs/`
3. Verify the agent responds correctly

## Troubleshooting

### Bot Not Receiving Messages

- Check that the app is published
- Verify event subscriptions are enabled
- Ensure the bot is added to the chat
- Check App ID and Secret are correct in config

### Authentication Errors

- Verify App Secret is correct (no extra spaces)
- Check that permissions are approved
- Restart the Gateway: `openclaw gateway restart`

### Message Sending Fails

- Check `im:message` permission is granted
- Verify the bot has access to the chat
- Check network connectivity to Feishu API

## Security Best Practices

1. **Never share App Secret**: Treat it like a password
2. **Use separate apps per agent**: Don't reuse credentials across agents
3. **Limit permissions**: Only request permissions the agent actually needs
4. **Monitor usage**: Check Feishu developer console for unusual activity
5. **Rotate secrets**: Periodically update App Secret and reconfigure

## Multiple Agents Setup

When running multiple agents:

| Agent Role | Feishu App Name | App ID | Purpose |
|------------|-----------------|--------|---------|
| customer-service | CS Bot | cli_xxx1 | Customer support |
| coding-assistant | Code Helper | cli_xxx2 | Programming help |
| research-helper | Research Bot | cli_xxx3 | Information gathering |

Each agent should have:
- Separate Feishu app
- Unique App ID and Secret
- Independent workspace and configuration
