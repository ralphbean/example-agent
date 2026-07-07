# example-agent

A minimal fullsend agent that posts a "hello world" comment on a GitHub issue.
Use this as a starting point for building your own agents.

## Layout

```
├── config.yaml              # Per-repo fullsend config
├── harness/example.yaml     # Wires agent, policy, env, and post-script
├── agents/example.md        # Agent prompt (writes JSON, no direct GitHub access)
├── policies/example.yaml    # Sandbox network policy (Vertex AI + read-only GitHub)
├── env/gcp-vertex.env       # Vertex AI credentials for Claude inference
└── scripts/post-example.sh  # Runs on host after agent exits; posts the comment
```

## How it works

1. The agent runs inside a sandboxed environment with read-only GitHub access.
2. It writes a JSON result containing the comment text to `$FULLSEND_OUTPUT_DIR/agent-result.json`.
3. The post-script runs on the host, reads the JSON, and posts the comment using `gh`.

The agent never writes to GitHub directly — all mutations happen in the post-script.

## Prerequisites

- [fullsend](https://github.com/fullsend-ai/fullsend/releases) CLI
- `gh` CLI, authenticated (`gh auth login`)
- GCP credentials for Vertex AI inference:
  - `GOOGLE_APPLICATION_CREDENTIALS` pointing to a service account JSON
  - `ANTHROPIC_VERTEX_PROJECT_ID`
  - `CLOUD_ML_REGION`
  - `GOOGLE_CLOUD_PROJECT`

## Run it

```bash
GITHUB_ISSUE_URL="https://github.com/owner/repo/issues/123" \
GH_TOKEN="$(gh auth token)" \
fullsend run example --fullsend-dir . --target-repo . --forge github
```
