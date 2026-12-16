# LiteLLM Proxy for Claude Code

A local [LiteLLM](https://docs.litellm.ai/) proxy on Fedora that routes Claude Code to other model providers and can rotate API keys.

## Requirements

- Fedora Linux
- Python 3.12 (Fedora 44 ships Python 3.14, which has compatibility issues with `orjson`)
- An API key for your provider

## Setup

```bash
sudo dnf install python3.12
python3.12 -m venv .venv
source .venv/bin/activate
pip install 'litellm[proxy]'
```

## Configuration

Create `config.yaml`:

```yaml
model_list:
  - model_name: gpt-6-astra
    litellm_params:
      model: openai/gpt-6-astra
      api_base: https://api.experientiallabs.ai/v1
      api_key: os.environ/EXPLABS_API_KEY

  # Key rotation: repeat a model_name with different keys
  - model_name: openrouter-pool
    litellm_params:
      model: openrouter/<model-id>
      api_key: os.environ/OPENROUTER_KEY_1
  - model_name: openrouter-pool
    litellm_params:
      model: openrouter/<model-id>
      api_key: os.environ/OPENROUTER_KEY_2

router_settings:
  routing_strategy: simple-shuffle
  num_retries: 2

general_settings:
  master_key: os.environ/LITELLM_MASTER_KEY
```

## Run

```bash
export EXPLABS_API_KEY="..."
export LITELLM_MASTER_KEY="sk-choose-something"
# plus OPENROUTER_KEY_1 / _2 if using the pool
litellm --config config.yaml --host 127.0.0.1 --port 4000
```

## Connect Claude Code

In a second terminal:

```bash
export ANTHROPIC_BASE_URL="http://127.0.0.1:4000"
export ANTHROPIC_AUTH_TOKEN="<your LITELLM_MASTER_KEY>"
export ANTHROPIC_MODEL="gpt-6-astra"
claude
```

## Troubleshooting

- **`orjson` install errors:** check that the virtualenv uses Python 3.12 (`python --version`).
- **Model not found:** `ANTHROPIC_MODEL` must match a `model_name` in `config.yaml`.
- **Auth errors:** confirm the keys are exported in the terminal running the proxy.

## Security

Keep keys in environment variables and never commit them.
