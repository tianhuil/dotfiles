---
name: vercel-ai-sdk-models
description: >-
  Configure and use custom LLM models with Vercel AI SDK.
  Covers OpenAI-compatible providers (opencode.ai Zen, z.ai), Google Gemini,
  and other custom endpoints. Use when setting up models in a project using
  @ai-sdk/openai-compatible or @ai-sdk/google.
---

# Vercel AI SDK Custom Models

## Models

| Provider | Model ID | Type |
|----------|----------|------|
| OpenCode Zen | `big-pickle` | Free via opencode.ai |
| OpenCode Zen | `minimax-m2.5-free` | Free via opencode.ai |
| OpenCode Zen | `hy3-preview-free` | Free via opencode.ai |
| OpenCode Zen | `nemotron-3-super-free` | Free via opencode.ai |
| OpenCode Zen | `gpt-5-nano` | Free via opencode.ai |
| Google | `gemini-2.5-flash` | Requires `GOOGLE_GENERATIVE_AI_API_KEY` |
| z.ai | `glm-5-turbo` | Requires `ZAI_API_KEY` |
| z.ai | `GLM-4.5-Air` | Requires `ZAI_API_KEY` |

---

## Vercel AI SDK Setup (TypeScript)

### Install

```bash
npm install ai @ai-sdk/openai-compatible @ai-sdk/google
```

### Provider: OpenCode Zen (Free Models)

```typescript
import { createOpenAICompatible } from "@ai-sdk/openai-compatible"

export const opencodeZen = createOpenAICompatible({
  name: "opencode-zen",
  apiKey: "public",
  baseURL: "https://opencode.ai/zen/v1",
})

// Use with generateText, streamText, etc.
import { generateText } from "ai"

const { text } = await generateText({
  model: opencodeZen("big-pickle"),
  prompt: "Hello world",
})
```

Available models: `big-pickle`, `minimax-m2.5-free`, `hy3-preview-free`, `nemotron-3-super-free`, `gpt-5-nano`

### Provider: z.ai

```typescript
import { createOpenAICompatible } from "@ai-sdk/openai-compatible"

export const zaiCodingPlan = createOpenAICompatible({
  name: "zai-coding-plan",
  apiKey: process.env.ZAI_API_KEY!,
  baseURL: "https://api.z.ai/api/coding/paas/v4",
})

// Use models
const { text } = await generateText({
  model: zaiCodingPlan("glm-5-turbo"),
  prompt: "Hello world",
})
```

Available models: `glm-5-turbo`, `GLM-4.5-Air`

### Provider: Google Gemini

```typescript
import { google } from "@ai-sdk/google"

// Uses GOOGLE_GENERATIVE_AI_API_KEY env var automatically
const { text } = await generateText({
  model: google("gemini-2.5-flash"),
  prompt: "Hello world",
})
```

---

## Environment Variables

| Variable | Provider | Required |
|----------|----------|----------|
| `ZAI_API_KEY` | z.ai | Yes |
| `GOOGLE_GENERATIVE_AI_API_KEY` | Google Gemini | Yes |
| _(none)_ | OpenCode Zen | No (uses `apiKey: "public"`) |
