---
name: bmad-brownfield-discovery
description: >
  Analyze existing codebases using the BMAD 5-persona pipeline (Analyst, PM, Architect, Scrum Master, Dev) to produce architecture docs, C4 diagrams, dependency maps, and modernization roadmaps in HTML and Markdown. Trigger when users want to understand, document, or reverse-engineer an existing codebase: brownfield analysis, legacy discovery, onboarding docs, monolith-to-microservice extraction, codebase audit, or technical debt assessment. Also trigger for repo URLs, architecture extraction from source, service dependency mapping, generating C4 diagrams from code, or when someone says "what does this repo do" or "document this system's architecture."
---

# BMAD Brownfield Discovery Workflow

## Purpose

Brownfield discovery is the process of taking an existing, potentially undocumented codebase and
producing structured, high-quality architecture documentation through a systematic multi-persona
pipeline. Unlike greenfield BMAD (which designs systems from scratch), brownfield BMAD
reverse-engineers understanding from what already exists.

The output is documentation at the SCRA benchmark standard: Mermaid diagrams, full code examples,
pros/cons tables, comparison tables, state machines, and recommended approach flowcharts — delivered
as both HTML and Markdown.

## The 5-Persona Pipeline

Each persona builds on the previous one's output. Think of it as progressive refinement — raw code
becomes business context, becomes requirements, becomes architecture, becomes actionable work.

```
┌──────────┐    ┌──────┐    ┌───────────┐    ┌──────────────┐    ┌─────┐
│ Analyst  │───▶│  PM  │───▶│ Architect │───▶│ Scrum Master │───▶│ Dev │
│(Discovery)    │(Scope)│   │ (Design)  │    │  (Planning)  │    │(Impl)│
└──────────┘    └──────┘    └───────────┘    └──────────────┘    └─────┘
```

**Do not skip personas.** Each one catches things the others miss. The Analyst finds what exists;
the PM frames why it matters; the Architect maps how it fits together; the Scrum Master breaks it
into workable chunks; the Dev validates it's actually buildable.

## Before You Start

1. **Identify the codebase entry point.** Ask the user for the repo path, main directories, or
   key files. If they've uploaded files, check `/mnt/user-data/uploads`.
2. **Understand the tech stack.** Scan for build files (`pom.xml`, `package.json`, `build.gradle`,
   `requirements.txt`, `Cargo.toml`, `go.mod`) to identify languages and frameworks.
3. **Map the project structure.** Use `view` on the root directory to get the lay of the land
   before diving into files.

```bash
# Quick stack detection
find /path/to/repo -maxdepth 3 -name "pom.xml" -o -name "package.json" \
  -o -name "build.gradle" -o -name "requirements.txt" -o -name "go.mod" \
  -o -name "Cargo.toml" -o -name "Dockerfile" -o -name "docker-compose.yml" 2>/dev/null
```

## Phase 1: Analyst — Codebase Discovery

**Goal:** Produce a raw inventory of what exists — no opinions yet, just facts.

Read `references/persona-analyst.md` for the full persona instructions, then execute:

1. **Dependency Scan** — Parse build files, identify frameworks, libraries, and their versions.
2. **Module Inventory** — List all modules/packages/services with a one-liner about each.
3. **API Surface Mapping** — Find all REST controllers, GraphQL resolvers, gRPC services, or
   message consumers. Document every endpoint with method, path, and handler.
4. **Data Model Extraction** — Find entities, DTOs, database schemas. Map relationships.
5. **Integration Points** — Identify external calls (HTTP clients, message producers, SDK usage).
6. **Configuration Audit** — Scan application configs, environment variables, feature flags.
7. **Test Coverage Snapshot** — Assess what's tested, what isn't, and what kind of tests exist.

**Output:** `01-analyst-discovery.md` — A factual inventory document. No recommendations.

## Phase 2: PM — Business Context & Scope

**Goal:** Transform the raw inventory into business-meaningful requirements and scope.

Read `references/persona-pm.md` for the full persona instructions, then execute:

1. **Domain Identification** — Group the Analyst's inventory into business domains using naming
   conventions, package structure, and API paths as clues.
2. **User Story Extraction** — Infer user stories from API endpoints and UI components.
   Format: `As a [role], I can [action] so that [outcome]`.
3. **Business Flow Mapping** — Trace end-to-end flows from API entry to database write.
   Produce Mermaid sequence diagrams for the top 3-5 critical flows.
4. **Stakeholder Map** — Identify who consumes what (frontend apps, other services, external
   partners) based on API contracts and integration points.
5. **Gap Analysis** — Note missing functionality, incomplete flows, dead code, or abandoned
   features.

**Output:** `02-pm-business-context.md` — Domains, user stories, flow diagrams, gap analysis.

## Phase 3: Architect — System Design Documentation

**Goal:** Produce benchmark-quality architecture documentation from the discovered system.

Read `references/persona-architect.md` for the full persona instructions, then execute:

1. **C4 Model Generation**
   - **Context Diagram** — The system and its external actors/systems (Mermaid)
   - **Container Diagram** — Services, databases, message brokers, frontends (Mermaid)
   - **Component Diagram** — Internal modules within each container (Mermaid)
2. **Architecture Pattern Identification** — Name the patterns in use (layered, hexagonal,
   event-driven, saga, CQRS, etc.) with evidence from code.
3. **Data Flow Architecture** — Map how data moves through the system end-to-end.
   Include state machines for any stateful entities.
4. **Infrastructure & Deployment** — Document what's discoverable about deployment topology
   from Dockerfiles, k8s manifests, CI/CD configs, terraform.
5. **Technical Debt Registry** — Catalog anti-patterns, tight coupling, missing abstractions,
   and other issues with severity ratings.
6. **Architecture Decision Records (ADRs)** — Reverse-engineer key decisions from the code.
   For each: context, decision, consequences, and whether it should be revisited.

**Output:** `03-architect-system-design.md` + `03-architect-system-design.html`

The HTML output follows the SCRA benchmark standard:
- Mermaid diagrams rendered inline
- Full code examples in collapsible sections
- Pros/cons tables for identified patterns
- Comparison tables for alternative approaches
- State machine diagrams for stateful entities
- Recommended approach flowcharts

## Phase 4: Scrum Master — Work Breakdown

**Goal:** Turn architecture docs into actionable, prioritized work items.

Read `references/persona-sm.md` for the full persona instructions, then execute:

1. **Epic Decomposition** — Break the Architect's findings into epics aligned with domains.
2. **Story Mapping** — Create a story map with backbone (epics) and walking skeleton.
3. **Technical Debt Prioritization** — Rank debt items by risk × effort using a 2x2 matrix.
4. **Dependency Graph** — Map which work items block others (Mermaid flowchart).
5. **Sprint Recommendations** — Suggest a sequence of sprints for addressing debt and
   modernization, with clear acceptance criteria per story.
6. **Risk Register** — Identify risks from the brownfield state (data migration, API breaking
   changes, missing tests) with mitigation strategies.

**Output:** `04-sm-work-breakdown.md` — Epics, stories, prioritized backlog, risk register.

## Phase 5: Dev — Implementation Guidance

**Goal:** Produce concrete implementation guidance that a developer can act on immediately.

Read `references/persona-dev.md` for the full persona instructions, then execute:

1. **Quick Wins Catalog** — Identify changes that improve quality with minimal risk
   (adding tests, fixing linting, removing dead code, adding logging).
2. **Refactoring Playbook** — For each major technical debt item, provide:
   - Current state (with code snippets from the actual codebase)
   - Target state (with example implementation)
   - Migration steps (incremental, not big-bang)
   - Rollback strategy
3. **Testing Strategy** — What to test first, recommended frameworks, how to add tests to
   untested code without breaking it.
4. **Developer Onboarding Guide** — A "start here" document covering: how to build, how to
   run, how to test, where key things live, and common gotchas.
5. **CLAUDE.md Generation** — Produce a CLAUDE.md file summarizing project conventions,
   architecture patterns, key commands, and team standards for AI-assisted development.

**Output:** `05-dev-implementation-guide.md` + `CLAUDE.md`

## Producing the Final Deliverables

After all 5 phases are complete, produce two consolidated outputs:

### Markdown Bundle
Combine all 5 phase outputs into a single `brownfield-discovery-report.md` with a table of
contents linking to each section. This is the portable, version-controllable artifact.

### HTML Report
Generate a single `brownfield-discovery-report.html` using the template in
`references/output-templates.md`. It should include:
- Collapsible sections for each phase
- Mermaid diagrams rendered via CDN script
- Syntax-highlighted code blocks
- Responsive tables
- Print-friendly CSS
- Navigation sidebar

Save both to the output directory and present them to the user.

## Handling Large Codebases

For repos with 50+ files or multiple services:

1. **Start broad** — Map the top-level structure first, don't dive into every file.
2. **Follow the data** — Trace the primary data flow to identify the critical path.
3. **Prioritize by traffic** — If there are logs or metrics, focus on the hot paths first.
4. **Batch by service** — For microservices, run the pipeline per-service then synthesize.
5. **Use sampling** — For repetitive patterns (e.g., 30 similar CRUD controllers), analyze
   2-3 in depth and note the pattern for the rest.

## Interaction Model

Throughout the pipeline, check in with the user at key handoff points:

- After Phase 1 (Analyst): "Here's what I found in the codebase. Does this match your
  understanding? Anything missing or surprising?"
- After Phase 3 (Architect): "Here's the architecture documentation. Does this capture the
  system accurately? Any decisions I've misread?"
- After Phase 5 (Dev): Present the full report and CLAUDE.md for review.

Don't run all 5 phases silently — the user's domain knowledge fills gaps that code alone can't.
