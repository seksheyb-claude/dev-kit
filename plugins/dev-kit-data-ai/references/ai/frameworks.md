# AI Framework Decision Matrix

> Reference used by `framework-selector` and `ai-researcher`. Status facts checked 26 December 2026.
> These libraries release weekly: confirm versions, language support and APIs in current documentation.

---

## Quick Picks

| Situation | Pick |
|-----------|------|
| One model call, or a short tool loop | The provider's own SDK, no framework |
| OpenAI-committed agents | OpenAI Agents SDK |
| Claude agents that work with files, shell and MCP | Claude Agent SDK |
| Gemini / Google Cloud | Google ADK |
| Microsoft / .NET | Microsoft Agent Framework |
| Stateful workflows: branching, checkpoints, human-in-the-loop, audit | LangGraph |
| Role-based multi-agent prototype | CrewAI |
| Document Q&A where retrieval quality decides | LlamaIndex |
| Explicit, inspectable document pipelines | Haystack |
| Broad integrations, requirements still moving | LangChain |

---

## Framework Profiles

### LangChain
- **Language:** Python, TypeScript. **Models:** any
- **Status:** 1.x. Legacy chains moved to `langchain-classic`, so pre-1.0 examples often fail
- **Best for:** many third-party integrations, a standard agent loop
- **Avoid if:** the use case is one well-defined call
- **Eval concerns:** task completion, retrieval quality

### LangGraph
- **Language:** Python, TypeScript. **Models:** any
- **Status:** 1.x
- **Best for:** durable, checkpointed, resumable workflows with human approval
- **Avoid if:** the flow is linear
- **Eval concerns:** state transitions, goal completion, tool-use accuracy

### LlamaIndex
- **Language:** Python, TypeScript. **Models:** any
- **Best for:** ingestion, parsing and retrieval over documents
- **Avoid if:** the main need is agent orchestration
- **Eval concerns:** context faithfulness, hallucination, retrieval precision and recall

### CrewAI
- **Language:** Python only (3.10 to 3.13). **Models:** any
- **Best for:** agents with defined roles; fast prototypes
- **Avoid if:** you need fine-grained state or recovery control
- **Eval concerns:** task decomposition, handoffs, loop detection

### OpenAI Agents SDK
- **Language:** Python, TypeScript. **Models:** built for OpenAI; others through adapters
- **Status:** OpenAI shut down Agent Builder, the Evals product (30 November 2026) and the Assistants API (August 2026). Do not plan on them
- **Best for:** agents, handoffs, guardrails, tracing and voice on OpenAI
- **Eval concerns:** instruction following, guardrails, escalation accuracy

### Claude Agent SDK
- **Language:** Python, TypeScript. **Models:** Claude
- **Status:** the former Claude Code SDK
- **Best for:** agents that read and write files, run commands, use MCP, hooks and subagents
- **Avoid if:** you need other model providers
- **Eval concerns:** tool-use correctness, safety, code quality

### Microsoft Agent Framework
- **Language:** .NET, Python (Go SDK separate). **Models:** any
- **Status:** 1.x; the successor to Semantic Kernel agents and AutoGen
- **Best for:** .NET and Azure teams
- **Eval concerns:** goal completion, code-execution correctness

### AG2
- **Status:** 1.0 is a rewrite imported as `ag2`; the old `autogen` API moved to AG2 Classic. Not a drop-in upgrade
- **Eval concerns:** conversation goal completion, loop detection
- **AutoGen (Microsoft) is archived and unmaintained. Do not start new work on it.**

### Google ADK
- **Language:** Python (3.11+), Java, Go, TypeScript. **Models:** built for Gemini; others through adapters
- **Status:** 2.x; check examples against the major version
- **Best for:** multi-agent apps on Google Cloud with session and memory built in
- **Eval concerns:** decomposition, tool use, session state consistency

### Haystack
- **Language:** Python (3.11+). **Models:** any
- **Best for:** explicit, auditable pipelines
- **Avoid if:** the main need is multi-agent work
- **Eval concerns:** extraction accuracy, pipeline output validity, retrieval quality

---

## Decision Dimensions

### By System Type

| System Type | Primary Framework(s) | Key Eval Concerns |
|-------------|---------------------|-------------------|
| RAG / Knowledge Q&A | LlamaIndex, LangChain, Haystack | Faithfulness, hallucination, retrieval precision/recall |
| Multi-agent orchestration | LangGraph, CrewAI, Google ADK, Microsoft Agent Framework | Decomposition, handoff quality, goal completion |
| Conversational assistants | Provider SDK or provider agent SDK | Tone, safety, instruction following, escalation |
| Structured data extraction | Provider structured outputs, LangChain, LlamaIndex | Schema compliance, extraction accuracy |
| Autonomous task agents | LangGraph, Claude Agent SDK, OpenAI Agents SDK | Guardrails, tool correctness, cost |
| Content generation | Provider SDK | Brand voice, factual accuracy, tone |
| Code automation | Claude Agent SDK | Correctness, safety, test pass rate |

### By Team and Stage

| Context | Recommendation |
|---------|----------------|
| Solo, prototyping | Provider SDK; CrewAI for role-based agents |
| Team, production, stateful | LangGraph |
| Team, requirements still moving | LangChain |
| Enterprise, .NET | Microsoft Agent Framework |

### By Model Commitment

| Preference | Framework |
|-----------|-----------|
| OpenAI-only | OpenAI Agents SDK |
| Claude-only | Claude Agent SDK |
| Gemini-committed | Google ADK |
| Model-agnostic | LangChain, LangGraph, LlamaIndex, CrewAI, Haystack, Microsoft Agent Framework |

---

## Anti-Patterns

1. A framework for what one SDK call does
2. A graph for a linear flow
3. A provider SDK used mainly with other providers' models
4. Starting new work on AutoGen, or following `autogen` examples with `ag2` 1.x
5. Copying pre-1.0 LangChain or LangGraph examples
6. Accepting vendor lock-in without recording the decision

---

## Combination Plays

| Pattern | Stack |
|---------|-------|
| RAG with observability | LlamaIndex + Langfuse or Arize Phoenix |
| Stateful agent with retrieval | LangGraph + LlamaIndex |
| Agents with prompt regression in CI | Any + Promptfoo |
