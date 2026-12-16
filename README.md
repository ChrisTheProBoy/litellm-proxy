# LiteLLM Proxy for Claude Code

A local [LiteLLM](https://docs.litellm.ai/) proxy that sits between Claude Code and other model providers. It runs on Linux, macOS, Windows or Docker.

## Contents

- [How it works](#how-it-works)
- [Features](#features)
- [Requirements](#requirements)
- [Installation](#installation)
- [Configuration](#configuration)
- [Running the proxy](#running-the-proxy)
- [Connecting Claude Code](#connecting-claude-code)
- [Running with Docker](#running-with-docker)
- [Troubleshooting](#troubleshooting)
- [Security](#security)

## How it works

```
Claude Code  ->  LiteLLM proxy (localhost:4000)  ->  Model provider
```

Claude Code sends requests to the proxy. The proxy looks up the requested model name, attaches the right API key, translates the request into the provider's format and returns the response.

## Features

- One local endpoint for several providers
- Short model names mapped to provider model IDs
- API key rotation across multiple keys
- Automatic retries on failed requests
- Provider keys stay in the proxy, not in Claude Code

## Requirements

- Python 3.12 recommended (newer versions may fail to install some dependencies, such as `orjson`)
- Claude Code
- An API key for at least one provider
- Docker (only for the Docker method)

## Installation

Create a project folder, then set up a virtual environment inside it.

**Linux and macOS**

```bash
python3.12 -m venv .venv
source .venv/bin/activate
pip install 'litellm[proxy]'
```

**Windows (PowerShell)**

```powershell
py -3.12 -m venv .venv
.venv\Scripts\Activate.ps1
pip install "litellm[proxy]"
```

> Do not install LiteLLM versions 1.82.7 or 1.82.8. Those PyPI releases were compromised with credential-stealing code.

## Configuration

Create a `config.yaml` file in the project folder.

### Model list (`model_list`)

One entry per model or key.

| Field | Purpose |
|---|---|
| `model_name` | The name Claude Code asks for |
| `litellm_params.model` | Provider prefix and model ID. Use `openai/` for OpenAI-compatible APIs |
| `litellm_params.api_base` | The provider's API URL, needed for custom endpoints |
| `litellm_params.api_key` | An environment variable reference, written as `os.environ/VARIABLE_NAME` |

The main model here is `gpt-6-astra`, served through Experiential Labs, with its key in `EXPLABS_API_KEY`.

### Key rotation (`router_settings`)

To rotate keys, add several entries with the same `model_name`, each using a different key variable.

| Setting | Purpose |
|---|---|
| `routing_strategy` | How requests are spread; `simple-shuffle` picks among entries at random |
| `num_retries` | How many times a failed request is retried |

### General settings (`general_settings`)

`master_key` is the password clients send to use the proxy. It should start with `sk-`.

## Running the proxy

Set your keys, then start the proxy from the project folder.

**Linux and macOS**

```bash
export EXPLABS_API_KEY="your-provider-key"
export LITELLM_MASTER_KEY="sk-choose-something"
litellm --config config.yaml --host 127.0.0.1 --port 4000
```

**Windows (PowerShell)**

```powershell
$env:EXPLABS_API_KEY="your-provider-key"
$env:LITELLM_MASTER_KEY="sk-choose-something"
$env:PYTHONUTF8="1"
litellm --config config.yaml --host 127.0.0.1 --port 4000
```

Check that it is running by opening `http://127.0.0.1:4000/health/liveliness`.

## Connecting Claude Code

Keep the proxy running and open a second terminal.

**Linux and macOS**

```bash
export ANTHROPIC_BASE_URL="http://127.0.0.1:4000"
export ANTHROPIC_AUTH_TOKEN="sk-choose-something"
export ANTHROPIC_MODEL="gpt-6-astra"
claude
```

**Windows (PowerShell)**

```powershell
$env:ANTHROPIC_BASE_URL="http://127.0.0.1:4000"
$env:ANTHROPIC_AUTH_TOKEN="sk-choose-something"
$env:ANTHROPIC_MODEL="gpt-6-astra"
claude
```

## Running with Docker

With `config.yaml` in the current folder and both keys set in your terminal (Linux, macOS or PowerShell):

```bash
docker run -v "${PWD}/config.yaml:/app/config.yaml" -e EXPLABS_API_KEY -e LITELLM_MASTER_KEY -p 127.0.0.1:4000:4000 ghcr.io/berriai/litellm:main-stable --config /app/config.yaml
```

## Troubleshooting

| Problem | What to check |
|---|---|
| Dependency install fails | The virtual environment uses Python 3.12 |
| `litellm` command not found | The virtual environment is activated |
| Model not found | `ANTHROPIC_MODEL` matches a `model_name` |
| 401 from the proxy | `ANTHROPIC_AUTH_TOKEN` matches the master key |
| 401 from the provider | The provider key is set in the proxy's terminal |
| Port already in use | Change `--port` and `ANTHROPIC_BASE_URL` together |
| Unsupported parameter errors | Add `drop_params: true` under `litellm_settings` |

To see detailed logs, start the proxy with `--detailed_debug`. Logs can contain prompts, so review them before sharing.

## Security

- Keep keys in environment variables and never commit them.
- Add `.venv/` and `.env` to `.gitignore`.
- Keep the proxy bound to `127.0.0.1` unless other machines need access.
