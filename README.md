# mihomo-linux-server-guide

让一台 Linux 服务器使用 Mihomo/Clash 上网，并且可以在本地浏览器里切换节点。

这个教程适合小白：你只需要会连 SSH、会复制命令、会把自己的代理配置放到服务器上。

## 这个仓库解决什么问题

很多 Linux 服务器没有图形界面，也没有方便的代理客户端。常见需求是：

- 服务器本身需要走代理联网。
- 代理节点需要能手动切换。
- 有些节点协议比较新，例如 `anytls`，必须用 Mihomo/Clash.Meta 这类 core。
- 不想把远程控制端口暴露到公网，只想自己本地安全访问。

`mihomo-linux-server-guide` 的方案是：

1. 在 Linux 服务器上运行 Mihomo core。
2. Mihomo 在服务器本机监听代理端口和控制端口。
3. 你在自己的电脑上用 SSH 端口转发连接服务器控制端口。
4. 本地浏览器打开 Yacd 面板，手动切换节点。

## Mihomo 和 Clash 的区别

简单理解：

| Core | 推荐程度 | 说明 |
| --- | --- | --- |
| Mihomo / Clash.Meta | 推荐 | 支持更多新协议和新功能，适合现在的新节点 |
| Clash | 兼容 | 老配置可能还能用，但新协议可能不支持 |

如果你的节点里有 `anytls`、较新的 reality/tuic/hysteria 等能力，优先使用 Mihomo。

## 最终效果

完成后你会得到：

| 地址 | 在哪里打开 | 用途 |
| --- | --- | --- |
| `127.0.0.1:7890` | 服务器上 | HTTP 代理 |
| `127.0.0.1:7891` | 服务器上 | SOCKS 代理 |
| `127.0.0.1:9090` | 服务器上 | Mihomo 控制端口 |
| `127.0.0.1:39090` | 你自己的电脑上 | 转发后的控制端口 |
| `https://yacd.metacubex.one/#/proxies` | 你自己的浏览器 | 切换节点 |

## 目录说明

```text
.
├── README.md
├── examples
│   ├── config.example.yaml
│   └── ssh-tunnel.example.sh
└── scripts
    ├── install-mihomo-linux-amd64.sh
    ├── start-mihomo.sh
    └── open-yacd-tunnel.sh
```

## 第 0 步：你需要准备什么

你需要有：

- 一台 Linux 服务器。
- 服务器 SSH 登录信息。
- 一个可用的 Mihomo/Clash 配置。

SSH 信息通常长这样：

```text
服务器地址：<SERVER_IP>
SSH 端口：<SSH_PORT>
用户名：<USER>
```

例如你自己的真实命令可能像这样：

```bash
ssh -p 11122 root@<SERVER_IP>
```

注意：README 里的 `<SERVER_IP>`、`<SSH_PORT>`、`<USER>` 都是占位符，不要把真实服务器信息提交到公开仓库。

## 第 1 步：把仓库放到服务器上

先 SSH 登录服务器：

```bash
ssh -p <SSH_PORT> <USER>@<SERVER_IP>
```

安装基础工具：

```bash
sudo apt update
sudo apt install -y git curl gzip
```

克隆仓库：

```bash
git clone https://github.com/<YOUR_GITHUB_NAME>/mihomo-linux-server-guide.git
cd mihomo-linux-server-guide
```

如果你是手动上传文件，也可以直接进入这个目录。

## 第 2 步：下载 Mihomo core

在服务器上执行：

```bash
bash scripts/install-mihomo-linux-amd64.sh
```

成功后会出现：

```text
bin/mihomo
```

检查一下：

```bash
./bin/mihomo -v
```

如果能看到版本号，说明 core 已经准备好。

## 第 3 步：准备配置文件

复制示例配置：

```bash
cp examples/config.example.yaml config.yaml
```

然后编辑：

```bash
nano config.yaml
```

你需要把自己的代理节点或 proxy-provider 放进去。

最重要的是保留这一行：

```yaml
external-controller: 127.0.0.1:9090
```

意思是：Mihomo 控制端口只监听服务器本机，不直接暴露到公网。之后我们通过 SSH 隧道访问它。

不要提交真实的 `config.yaml`。仓库 `.gitignore` 已经默认忽略它。

## 第 4 步：启动 Mihomo

在服务器上运行：

```bash
bash scripts/start-mihomo.sh
```

正常情况下你会看到 Mihomo 启动日志。这个终端不要关，先保持它运行。

如果你想后台运行，可以用 `tmux`：

```bash
sudo apt install -y tmux
tmux new -s mihomo
bash scripts/start-mihomo.sh
```

退出 tmux 但保持程序运行：

```text
按 Ctrl+B，然后按 D
```

下次回到这个窗口：

```bash
tmux attach -t mihomo
```

## 第 5 步：让服务器命令走代理

Mihomo 启动后，服务器本机可以使用代理端口。

临时让当前终端走代理：

```bash
export http_proxy=http://127.0.0.1:7890
export https_proxy=http://127.0.0.1:7890
export all_proxy=socks5://127.0.0.1:7891
```

测试网络：

```bash
curl -I https://www.google.com
```

如果返回 `HTTP/2 200`、`HTTP/1.1 200`、`301`、`302` 之类的响应，通常说明能连通。

取消代理：

```bash
unset http_proxy https_proxy all_proxy
```

## 第 6 步：从本地电脑转发控制端口

这一步是在你的本地电脑执行，不是在服务器上执行。

打开你本地的终端，运行：

```bash
ssh -N -o ExitOnForwardFailure=yes \
  -L 39090:127.0.0.1:9090 \
  -p <SSH_PORT> <USER>@<SERVER_IP>
```

单行版本：

```bash
ssh -N -o ExitOnForwardFailure=yes -L 39090:127.0.0.1:9090 -p <SSH_PORT> <USER>@<SERVER_IP>
```

脱敏示例：

```bash
ssh -N -o ExitOnForwardFailure=yes -L 39090:127.0.0.1:9090 -p 11122 root@<SERVER_IP>
```

这个命令的意思是：

- 本地电脑打开 `127.0.0.1:39090`。
- 访问这个端口时，实际连到服务器上的 `127.0.0.1:9090`。
- `-N` 表示只做端口转发，不打开远程 shell。
- `ExitOnForwardFailure=yes` 表示转发失败就直接退出，避免假成功。

命令运行后不要关闭这个终端。关闭后隧道就断了。

## 第 7 步：打开 Yacd 切换节点

在你本地浏览器打开：

```text
https://yacd.metacubex.one/#/proxies
```

如果页面要求填写 API 地址，填写：

```text
http://127.0.0.1:39090
```

如果你在 `config.yaml` 里设置了：

```yaml
secret: "xxx"
```

那 Yacd 里也要填写这个 secret。

进入面板后，打开 `Proxies` 页面，选择代理组，然后点击你想使用的节点。

## Windows：用 MobaXterm 做端口转发

如果你不想敲 SSH 转发命令，也可以用 MobaXterm。

打开 MobaXterm：

1. 点击 `Tunneling`。
2. 点击 `New SSH tunnel`。
3. 选择 `Local port forwarding`。
4. 填写本地端口和远程目标。

建议配置：

| 字段 | 填什么 |
| --- | --- |
| Forwarded port | `39090` |
| SSH server | `<SERVER_IP>` |
| SSH login | `<USER>` |
| SSH port | `<SSH_PORT>` |
| Remote server | `127.0.0.1` |
| Remote port | `9090` |

示意图：

![MobaXterm SSH tunnel example](docs/images/mobaxterm-tunnel.svg)

注意：上传截图前，请把真实 IP、用户名、私钥路径、token、订阅地址全部打码。

## 常见问题

### 打不开 Yacd，显示连接失败

先确认 SSH 隧道还在运行。然后在本地电脑执行：

```bash
curl http://127.0.0.1:39090/version
```

如果有 JSON 返回，说明隧道和 controller 正常。

如果连接失败，检查：

- Mihomo 是否还在服务器上运行。
- `external-controller` 是否是 `127.0.0.1:9090`。
- 本地 SSH 转发命令是否还开着。
- 服务器 SSH 端口、用户名、地址是否正确。

### Mihomo 启动失败

常见原因：

- `config.yaml` 格式错误。
- 配置里的节点字段不兼容当前 core。
- `9090`、`7890` 或 `7891` 已经被占用。

检查端口：

```bash
ss -lntp | grep -E '7890|7891|9090'
```

### 节点切换了，但服务器命令还是不能联网

确认当前 shell 设置了代理环境变量：

```bash
env | grep -i proxy
```

如果没有，重新执行：

```bash
export http_proxy=http://127.0.0.1:7890
export https_proxy=http://127.0.0.1:7890
export all_proxy=socks5://127.0.0.1:7891
```

### anytls 节点不能用

优先确认你运行的是 Mihomo/Clash.Meta，而不是老 Clash core：

```bash
./bin/mihomo -v
```

如果配置来自订阅转换，也要确认转换后的配置确实保留了 `anytls` 相关字段。

## 安全规则

请务必遵守：

- 不要把 `config.yaml` 提交到 GitHub。
- 不要把订阅 URL、节点密码、token、真实服务器 IP 提交到 GitHub。
- 不要把 `external-controller` 改成 `0.0.0.0:9090` 暴露到公网。
- 推荐只用 `127.0.0.1:9090` 加 SSH 隧道访问。
- 截图上传前必须脱敏。

## 一句话流程

服务器上：

```bash
git clone https://github.com/<YOUR_GITHUB_NAME>/mihomo-linux-server-guide.git
cd mihomo-linux-server-guide
bash scripts/install-mihomo-linux-amd64.sh
cp examples/config.example.yaml config.yaml
nano config.yaml
bash scripts/start-mihomo.sh
```

本地电脑上：

```bash
ssh -N -o ExitOnForwardFailure=yes -L 39090:127.0.0.1:9090 -p <SSH_PORT> <USER>@<SERVER_IP>
```

浏览器打开：

```text
https://yacd.metacubex.one/#/proxies
```
