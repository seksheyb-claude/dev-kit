---
name: rag-architect
description: Use to design, build or fix retrieval for an AI system — RAG, semantic or hybrid search, vector databases, embeddings, chunking, reranking, or poor retrieval quality.
license: MIT
---

# RAG Architect

The outcome is retrieval whose quality is measured on the project's own data, not assumed.

## Core Workflow

1. **Requirements:** the questions people ask, the sources and how often they change, who may see what, and the response time.
2. **Vector Store Design**: read `AI-SPEC.md` Section 2 (`## 2. Framework`) first, at the `ai_spec_path` you were given, default `docs/milestones/<M>/specs/<NNN>-<slug>/AI-SPEC.md`. If it already records a vector store or embedding model decision, **adopt it** and only validate it against the requirements. Surface any conflict to the operator; do not decide again silently. A missing `AI-SPEC.md` is not fatal: say so, and choose the store and schema here.
3. **Chunking:** split on the document's own structure, and keep source, section and access rights with every chunk.
4. **Retrieval Pipeline:** hybrid search, then reranking. Embeddings are already resolved by step 2 when `AI-SPEC.md` provided it; otherwise compare several on the project's data.
5. **Evaluation:** a labelled set from real questions, before the model is connected. Go on at context precision 0.7 and context recall 0.6.

System architecture diagram (ingestion + retrieval pipelines): invoke the `diagram` skill via the Skill tool; this skill decides what it shows.

## Traps

- Measure retrieval and answers apart. A good answer can hide bad retrieval, and the other way round.
- Queries and documents must use the same embedding model and version. Many models also need a different prefix or input type for each. A model change means embedding everything again, so store the version and plan the switch.
- Apply tenant and access filters inside the search, not on its results. Filtering afterwards leaks data or returns too few results, and approximate indexes can return fewer than asked when a filter is narrow.
- Give chunks deterministic IDs so that ingestion can run again, and delete the chunks of removed or changed documents.
- Retrieved text is untrusted. It can carry instructions, so treat it as data and limit what the model may do with it.
- Take model IDs, prices, limits and client APIs from current documentation.
