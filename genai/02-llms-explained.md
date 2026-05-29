# 2 — LLMs Explained

## What an LLM actually does

A **Large Language Model** does one thing: given some text, predict the most likely next chunk of text.

That's it. Everything else — chat, code completion, document Q&A — is built by feeding the model the right inputs and reading its outputs in clever ways.

### Analogy: incredibly aggressive autocomplete

Your phone's autocomplete suggests the next word.

An LLM is the same idea, but:
- Trained on billions of words across the open internet.
- Predicts the next token, then the next, then the next — for thousands of tokens at a time.
- Pays attention to *all* the words before, not just the last one.

That's why it can write a whole Bicep template: it's "autocompleting" the file, having seen thousands of similar files during training.

## The transformer

Modern LLMs are built on the **transformer architecture**. The key idea is **attention** — for every token the model produces, it can selectively look back at any previous token and decide how much it matters.

Compared to older RNN-based models, transformers:
- Look at all words at once (not sequentially).
- "Attend" to anything relevant, not just nearby tokens.
- Parallelize beautifully on GPUs.

## Tokens, not words

LLMs see **tokens**. One token is ~3-4 characters. Whitespace counts. This matters because:

- Cost is per token (Azure OpenAI's pricing is per 1k input + 1k output tokens).
- Context limits are in tokens.
- The model's math is on token IDs, not English.

## Training stages

1. **Pre-training** — model sees trillions of tokens of internet text. Learns grammar, code patterns, jokes, facts, biases.
2. **Supervised fine-tuning** — humans write good responses to a set of prompts; model imitates.
3. **RLHF / preference tuning** — humans rank pairs of outputs; model learns what people prefer.

After all that, you have a **chat-tuned model** — shaped to be a helpful assistant.

## Why LLMs hallucinate

The model's job is to produce **plausible-sounding text**. It has no separate "truth" signal. If your prompt asks about something the model doesn't know:

- It can't say "I don't know" by default — that's learned behavior.
- It will produce something that *looks* like a correct answer.

How to reduce hallucination:

- **Ground the model** in real data via RAG (paste docs into the prompt).
- **Give it tools** — let it actually run a command or look up a fact.
- **Ask for citations** — and verify them.
- **Use lower temperature** for factual tasks.

## Context window

The most important number per model:

- GPT-3.5 (2022): 4,000 tokens.
- GPT-4 (2023-24): 8k → 32k → 128k.
- Claude Sonnet (2024): 200k.
- Claude Opus 4.x (2025-26): 200k+, with extended caching.
- Gemini 1.5 Pro: 1-2 million tokens.

Bigger context = the model can read more of your environment at once.

## Frontier model families (mid-2026)

| Family | Vendor | Strengths |
|---|---|---|
| **Claude** | Anthropic | Coding, long context, careful reasoning |
| **GPT** | OpenAI / Azure OpenAI | Broad capability, image understanding |
| **Gemini** | Google | Massive context, multimodal |
| **Llama** | Meta (open weights) | Self-hostable |
| **Phi** | Microsoft (open) | Small models, edge-friendly |

For Azure-admin tasks (writing Bicep, KQL, ARM, PowerShell), all the top models are competent. Differences emerge on very long context (Gemini), tool-use (Claude), and Microsoft-product knowledge (GPT-4 via Azure OpenAI is well-tuned here).

## Azure OpenAI vs OpenAI

- **OpenAI** — the consumer / developer offering at openai.com.
- **Azure OpenAI** — same models, but:
  - Hosted in Azure regions you choose.
  - Integrated with Entra ID, Private Endpoints, Key Vault.
  - Data not used for training (by default).
  - Includes Microsoft SLA, content safety filters, region-specific compliance.
  - Suitable for regulated workloads.

If your company has compliance constraints, Azure OpenAI is the cleaner answer.

## The "agent" leap

A bare LLM is a function: text in, text out. An **agent** is an LLM that can:

1. Read its environment (files, tickets, Azure resources).
2. Decide on an action.
3. Call a tool to do it (write a file, run `az` command, query KQL).
4. Observe the result.
5. Loop until done.

That's what coding agents like Claude Code and Copilot for Azure are doing under the hood. The next module compares them.

## Navigation

- ⬅ [Module 1 — GenAI Fundamentals](01-genai-fundamentals.md)
- ➡ [Module 3 — Coding Agents Overview](03-coding-agents-overview.md)
