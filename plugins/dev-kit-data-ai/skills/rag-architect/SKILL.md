---
name: rag-architect
description: Designs and implements production-grade RAG systems by chunking documents, generating embeddings, configuring vector stores, building hybrid search pipelines, applying reranking, and evaluating retrieval quality. Use when building RAG systems, vector databases, or knowledge-grounded AI applications requiring semantic search, document retrieval, context augmentation, similarity search, or embedding-based indexing.
license: MIT
metadata:
  version: "1.1.0"
  domain: data-ml
  triggers: RAG, retrieval-augmented generation, vector search, embeddings, semantic search, vector database, document retrieval, knowledge base, context retrieval, similarity search
  role: architect
  scope: system-design
  output-format: architecture
  related-skills: python-pro, database-optimizer, monitoring-expert, api-designer, diagram
---

# RAG Architect

The outcome is a retrieval system whose quality is measured on the project's own data, not assumed.

## Core Workflow

1. **Requirements Analysis** — Identify retrieval needs, latency constraints, accuracy requirements, and scale
2. **Vector Store Design** — Check `AI-SPEC.md` Section 2 (`## 2. Framework`, at the `ai_spec_path` the orchestrator supplied — default `docs/milestones/<M>/specs/<NNN>-<slug>/AI-SPEC.md`) first. If it already records a vector store or embedding model decision, **adopt it**: name the recorded stack and reduce this step to *validating* that choice against this system's latency/scale/accuracy requirements — where validation surfaces a genuine conflict (the recorded stack cannot meet a stated requirement), surface it to the operator explicitly rather than silently re-deciding. A missing `AI-SPEC.md` is not fatal — note it and run the full selection flow below unchanged: select database, schema design, indexing strategy, sharding approach.
3. **Chunking Strategy** — Document splitting, overlap, semantic boundaries, metadata enrichment
4. **Retrieval Pipeline** — Query transformation, hybrid search, reranking, and embedding selection (already resolved by step 2 when `AI-SPEC.md` provided it; otherwise select and evaluate here)
5. **Evaluation & Iteration** — Metrics tracking, retrieval debugging, continuous optimization

## Reference Guide

Load detailed guidance based on context:

| Topic | Reference | Load When |
|-------|-----------|-----------|
| Vector Databases | `references/vector-databases.md` | Comparing Pinecone, Weaviate, Chroma, pgvector, Qdrant |
| Embedding Models | `references/embedding-models.md` | Selecting embeddings, fine-tuning, dimension trade-offs |
| Chunking Strategies | `references/chunking-strategies.md` | Document splitting, overlap, semantic chunking |
| Retrieval Optimization | `references/retrieval-optimization.md` | Hybrid search, reranking, query expansion, filtering |
| RAG Evaluation | `references/rag-evaluation.md` | Metrics, evaluation frameworks, debugging retrieval |

## Constraints

### MUST DO
- Evaluate multiple embedding models on your domain data before committing — unless `AI-SPEC.md` Section 2 already records a stack decision, in which case validate that decision against this system's requirements instead of re-deriving it
- Measure precision@k, recall@k, MRR and NDCG on a labelled set; reach context precision 0.7 and context recall 0.6 before wiring in the LLM
- For production: hybrid search, reranking, metadata filters for tenants, idempotent ingestion with deterministic IDs, versioned embeddings with a migration path
- Take model IDs, prices and client APIs from current documentation; the examples in `references/` age

## Output Templates

1. System architecture diagram (ingestion + retrieval pipelines) — invoke the `diagram` skill via the Skill tool; this skill decides which components and flows it shows
2. Vector database selection with trade-off analysis — or, when `AI-SPEC.md` Section 2 already records the stack, the AI-SPEC stack decision plus validation against this system's requirements
3. Chunking strategy with examples and rationale
4. Retrieval pipeline design (query → results)
5. Evaluation plan with metrics and pass/fail thresholds
