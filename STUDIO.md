# Talking Head Studio testers

This public repo is a copy of [mobile-agent-testers](https://github.com/pierridotite/mobile-agent-testers) (MIT, Pierre Raffalli), configured to test [Talking Head Studio](https://github.com/wrg32786/aigent-talking-head) as a website in phone browsers.

It does not change the Studio repo. Testers look for new-user friction, accessibility problems, and language or layout issues on a small screen.

## How Studio is served

Studio is a local web app. It only answers on localhost (`127.0.0.1`) and is not on GitHub Pages. There is no public Studio URL.

The `studio-web-testers.yml` workflow therefore, on each free Linux runner:

1. Checks out `wrg32786/aigent-talking-head` (the `studio_ref` input, or the default branch).
2. Runs `npm ci` / `npm install` and starts `node kit/studio/server.mjs --port 4790 --no-open`.
3. Points the phone-browser testers at `http://127.0.0.1:4790`.

That works because the browser and Studio share the runner. A hosted public URL would be rejected by Studio's localhost-only check, unless Studio itself were changed (we are not doing that).

The testers cannot use a camera, and a file picker may not work, so they may not finish a render. They still walk New video, the defaults, repo and reference paths, and report what gets in the way.

## What is already set up

- This repo is public, so GitHub-hosted runners are free.
- A results encryption key pair was created. The public half is `results_public.pem` in this repo. The private half is only on the machine that ran setup, at `~/.mobile-agent-testers/wrg32786_studio-agent-testers.pem`. Keep that file. You need it to decrypt reports with `bash scripts/collect.sh <run-id>`.
- The `ARTIFACT_PASSPHRASE` Actions secret is already set (used to encrypt uploaded artifacts).

## The one thing blocking a first run

A model secret is not set. Do not start the workflow until you add one of these in
**https://github.com/wrg32786/studio-agent-testers/settings/secrets/actions**:

| Secret name | What to paste | When to use it |
|---|---|---|
| `CLAUDE_CODE_OAUTH_TOKEN` | The token from `claude setup-token` (Claude Pro or Max subscription) | Preferred if you already pay for Claude Code |
| `ANTHROPIC_API_KEY` | An Anthropic API key starting with `sk-ant-api` | Pay per token instead of a subscription |

Only one of those two is required. Optional: `LLM_API_KEY` plus the `llm_base_url` input, for an Anthropic-compatible proxy (see [docs/cheaper-models.md](docs/cheaper-models.md)).

You can set the secret with the GitHub CLI, from a machine where you can paste the token (it is hidden):

```bash
# Subscription token
gh secret set CLAUDE_CODE_OAUTH_TOKEN --repo wrg32786/studio-agent-testers

# Or API key
gh secret set ANTHROPIC_API_KEY --repo wrg32786/studio-agent-testers
```

Do not put the token in a file in this repo, and do not start a run just to test the wiring. A run spends model credit: about $0.15 to $0.55 per persona. The default first run is six personas, so roughly $1 to $3.

## When the secret is in place

```bash
# Default first run: rosa, dan, maya, sam, sofie, yara
gh workflow run studio-web-testers.yml --repo wrg32786/studio-agent-testers

# A cheaper two-persona check
gh workflow run studio-web-testers.yml --repo wrg32786/studio-agent-testers \
  -f web_personas=rosa,sofie -f model=haiku

# Pin Studio to a release tag or SHA
gh workflow run studio-web-testers.yml --repo wrg32786/studio-agent-testers \
  -f studio_ref=v1.32.1
```

Then:

```bash
gh run watch --repo wrg32786/studio-agent-testers
bash scripts/collect.sh "$(gh run list --repo wrg32786/studio-agent-testers --workflow studio-web-testers.yml -L 1 --json databaseId -q '.[0].databaseId')"
```

`collect.sh` must run on the machine that holds the private key.

## Personas

The original mobile-agent-testers personas are unchanged. These web personas were added for Studio:

| Id | Path | Device | Notes |
|---|---|---|---|
| `rosa` | First-timer, every default | iPhone SE | The v2.0 bar: can anyone make a good video with no choices? |
| `dan` | Own footage, no reference | Pixel 7, dark mode | |
| `maya` | Own footage and a reference, Copy the look | iPhone 15 Pro Max | |
| `sam` | Repo video (`aigent-os`) | Galaxy S24, increased contrast | |
| `priya` | Record in Studio and a reference, Recreate | iPhone 15 Pro Max | Not in the default first run (no camera in CI) |
| `sofie` | Start a video, accessibility | iPhone SE, Swedish, contrast and reduced motion | |
| `yara` | First screens, right to left | Pixel 7, Arabic | |
| `hiro` | New video, defaults, Japanese | iPhone 15 Pro Max, dark mode | Not in the default first run; add with `web_personas` |

The default `web_personas` list is `rosa,dan,maya,sam,sofie,yara`. Add `priya` or `hiro`, or pass `all` for every web persona (including the template's `tom`, `amelie`, `lena`, `arjun`).

Do not run the original `agent-testers.yml` workflow with its demo defaults. That tests the template's TinyTodo app on Android and iOS and would spend model credit. For Studio, use `studio-web-testers.yml` only.
