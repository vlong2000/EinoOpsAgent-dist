# 配置说明

## 环境变量

项目使用 `.env` 文件管理配置。首次运行时无需手动创建，启动脚本会自动从 `.env.example` 复制一份。

`.env.example` 只保留必填项与几个常用改项，其余配置项均有默认值，按需在 `.env` 中追加即可。

### 配置项说明

| 变量 | 示例值 | 必填 | 说明 |
|---|---|---|---|
| `MODEL_PROVIDER` | `openai` | 否 | 大模型提供商，目前仅支持 `openai`（兼容 OpenAI 格式的 API），默认 `openai` |
| `OPENAI_API_KEY` | `sk-xxx` | ✅ | API 密钥，请替换为真实有效的 Key |
| `OPENAI_MODEL` | `gpt-4o-mini` | ✅ | 模型名称，如 `gpt-4o-mini`、`gpt-4o`，或网关提供的模型 ID |
| `OPENAI_BASE_URL` | `https://api.openai.com/v1` | ✅ | API 端点，支持所有兼容 OpenAI 协议的第三方服务 |
| `SERVER_PORT` | `8080` | 否 | Web 服务端口，默认 `8080` |
| `SERVER_HOST` | `127.0.0.1` | 否 | 监听地址，默认只监听本机回环（同时监听 `127.0.0.1` 与 `::1`）；改为 `0.0.0.0` 可供局域网访问 |
| `SERVER_MODE` | `release` | 否 | 运行模式，`debug` 输出详细日志，`release` 仅输出警告以上级别，默认 `release` |
| `API_TOKEN` | 空 | 否 | 接口鉴权令牌；配置后 `/api/` 接口需携带 `Authorization: Bearer <token>`，浏览器打开控制台时由页面自动下发 Cookie，无需手工填写 |
| `CORS_ALLOWED_ORIGINS` | 空 | 否 | 跨域白名单，逗号分隔；留空表示仅同源（`localhost` / `127.0.0.1` / `[::1]` 回环别名视为同源）；`*` 表示全部放开 |
| `KNOWLEDGE_BASE_PATH` | `./data/knowledge_base/` | 否 | 知识库路径（预留项，当前内置故障知识库不读取该路径） |
| `FILE_READER_WATCH_DIR` | `./data` | 否 | 文件工具监控根目录，list_files/read_file/search_file 只能访问此目录内的相对路径，默认 `./data` |
| `FILE_READER_CHUNK_SIZE` | `30000` | 否 | 文件读取分块大小（按字符累计切块），默认 `30000` |
| `FILE_READER_MAX_SEARCH_RESULTS` | `50` | 否 | search_file 单文件最多返回的匹配条数，默认 `50` |
| `OPS_TOOLS_ENABLED` | `false` | 否 | 是否启用额外运维工具（网元状态、告警、ping、知识库），默认关闭 |
| `AGENT_MAX_STEP` | `40` | 否 | 单轮推理最大轮次（模型思考一次算一轮，一轮内可并发多个工具调用），默认 `40`，复杂场景可调到 `60`；内部按每轮 2 个执行步换算并预留 1 轮收尾余量 |
| `LLM_LOG_ENABLED` | `false` | 否 | 是否记录模型交互日志（含请求与响应正文），默认关闭 |
| `LLM_LOG_DIR` | `./logs/llm` | 否 | 模型交互日志目录，`LLM_LOG_ENABLED=true` 时生效 |

## 常见场景配置

### 局域网访问

```ini
SERVER_HOST=0.0.0.0
# 同网段可访问时建议同时开启鉴权
API_TOKEN=请替换为随机字符串
```

### 使用本地部署的 Ollama

```ini
MODEL_PROVIDER=openai
OPENAI_API_KEY=sk-fake
OPENAI_MODEL=llama3
OPENAI_BASE_URL=http://localhost:11434/v1
```

### 使用 OpenRouter

```ini
MODEL_PROVIDER=openai
OPENAI_API_KEY=sk-or-xxx
OPENAI_MODEL=mistral-medium
OPENAI_BASE_URL=https://openrouter.ai/api/v1
```

### 使用 360 智海

```ini
MODEL_PROVIDER=openai
OPENAI_API_KEY=xxx
OPENAI_MODEL=qwen2.5-72b-instruct
OPENAI_BASE_URL=https://ai.360.cn/api/v1
```

## 快速启动

### Windows
```cmd
# 双击运行（需同目录存在 eino-ops-agent.exe 与 .env）
start-agent.cmd
```

### Linux
```bash
chmod +x start.sh
./start.sh
```

## 验证服务

```bash
curl http://127.0.0.1:8080/health
```

预期响应：
```json
{"status":"ok","service":"eino-ops-agent","agent_ready":true}
```

## 常见问题

### 1. 连接模型失败
- 检查 `OPENAI_BASE_URL` 是否可达：`curl -I <base_url>`
- 检查 `OPENAI_API_KEY` 是否有效
- 本地 Ollama 需确保 `ollama serve` 正在运行

### 2. 端口被占用
修改 `SERVER_PORT` 为其他端口（如 8081）；同时确认没有重复启动实例

### 3. 文件工具权限限制
`FILE_READER_WATCH_DIR` 限制了文件工具只能访问指定目录，如需访问其他目录，修改该路径或把文件放入该目录

### 4. 接口返回 401
配置了 `API_TOKEN` 但请求未带令牌。命令行调用需加 `-H "Authorization: Bearer <token>"`；浏览器打开控制台不受影响

### 5. 接口返回 413
请求体超过 1MB 上限，请精简请求内容

### 6. 跨域被拦截
默认仅同源。若需其他页面调用，把来源加入 `CORS_ALLOWED_ORIGINS`，如 `http://192.168.1.10:5173`
