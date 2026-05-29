# 1 — GenAI Fundamentals

## What is generative AI?

**Generative AI** is a family of machine-learning models that **produce new content** — text, code, images, audio, video — rather than just classifying or predicting from existing content.

| "Traditional" ML | Generative AI |
|---|---|
| "Is this email spam?" | "Write me a polite reply to this email." |
| "What's tomorrow's temperature?" | "Write a weather report for tomorrow." |
| "Detect anomalies in metrics." | "Summarize last week's outages." |
| Outputs a label/number | Outputs a paragraph/image/code |

This module is on **AZ-900** as of January 2026 — Microsoft added Azure OpenAI, AI Foundry, Copilot family, and the **6 Responsible AI principles** to the exam.

### Why now?

Three things converged ~2017-2022:

1. **The transformer architecture** (2017 paper "Attention Is All You Need") made it practical to train on huge text corpora.
2. **GPU + data scaling** — models keep getting better the more compute and data you throw at them.
3. **Instruction tuning + RLHF** — making models actually helpful, not just statistically plausible.

### Analogy: a very well-read intern

Picture an intern who has read every public book, every Stack Overflow answer, every Azure doc. They can:
- Recall patterns instantly.
- Mimic styles they've seen.
- Combine ideas from different domains.

But they:
- Don't know your *private* environment.
- Confidently make things up sometimes ("hallucinate").
- Have no real-world side effects unless you give them tools.

That's the mental model.

## Microsoft's Responsible AI principles (AZ-900 exam!)

Microsoft groups them into six:

1. **Fairness** — the system treats all groups equitably.
2. **Reliability & safety** — fails gracefully, no harm.
3. **Privacy & security** — data is protected, used only as intended.
4. **Inclusiveness** — works for users with diverse backgrounds and abilities.
5. **Transparency** — users understand what the system is doing.
6. **Accountability** — humans are responsible for AI outcomes.

Expect at least one AZ-900 question on these.

## Common terms

| Term | Meaning |
|---|---|
| **LLM** (Large Language Model) | Neural net trained to predict next text token |
| **Token** | A chunk of text (~3-4 chars). "Hello" = 1 token. |
| **Context window** | How many tokens the model can consider at once |
| **Prompt** | The text you give the model |
| **System prompt** | App-defined instructions shaping behavior |
| **Hallucination** | When the model fluently says something false |
| **Embedding** | A vector representation of text for similarity search |
| **RAG** (Retrieval-Augmented Generation) | Look up docs at query time, paste into prompt |
| **Fine-tuning** | Further training on your data |
| **Agent** | LLM with tools (read files, run commands, call APIs) |
| **Multimodal** | Handles images / audio / video too |

## Microsoft's GenAI stack (you'll see these on AZ-900)

| Layer | Service |
|---|---|
| Foundation models | **Azure OpenAI Service** (GPT, DALL-E, Whisper), **Azure Models from partners** |
| Build-and-deploy platform | **Azure AI Foundry** (formerly AI Studio) |
| Pre-built APIs | **Azure AI Services** (Vision, Speech, Language, Decision) |
| Consumer + biz copilots | **Microsoft Copilot** (M365, Bing, Security, Power Platform) |
| Developer copilot | **GitHub Copilot** |
| Azure-admin copilot | **Microsoft Copilot in Azure** |

## What GenAI is good at

- Drafting code that follows known patterns (Bicep, Terraform, KQL).
- Translating between languages (ARM JSON → Bicep, English → KQL).
- Summarizing long output (audit logs, incident timelines).
- Explaining unfamiliar code or error messages.
- Generating tests, docstrings, READMEs.

## What GenAI is NOT good at

- Truly novel design without enough context.
- Strict mathematical reasoning.
- Knowing what's true in *your* environment without being told.
- Being sure when it's wrong.
- Replacing review and judgment.

## Implication for Azure engineers

- Junior admins can do more solo with AI help.
- Senior admins shift from typing to reviewing, specifying, and curating context.
- Whole new failure modes — hallucinated cmdlets, wrong API versions, plausible-but-wrong KQL — that you need to catch.

## Navigation

- ⬅ [GenAI index](README.md)
- ➡ [Module 2 — LLMs Explained](02-llms-explained.md)
