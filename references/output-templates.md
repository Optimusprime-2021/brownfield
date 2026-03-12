# Output Templates

## HTML Report Template

Use this template structure for the consolidated HTML report. The report should be a single
self-contained HTML file with embedded CSS and JavaScript.

```html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>[Project Name] — Brownfield Discovery Report</title>
    <script src="https://cdn.jsdelivr.net/npm/mermaid/dist/mermaid.min.js"></script>
    <style>
        /* CSS variables for theming */
        :root {
            --bg-primary: #ffffff;
            --bg-secondary: #f8f9fa;
            --bg-code: #1e1e2e;
            --text-primary: #1a1a2e;
            --text-secondary: #4a4a6a;
            --accent: #3b82f6;
            --accent-hover: #2563eb;
            --border: #e2e8f0;
            --success: #10b981;
            --warning: #f59e0b;
            --danger: #ef4444;
            --sidebar-width: 280px;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            line-height: 1.7;
            color: var(--text-primary);
            background: var(--bg-primary);
        }

        /* Sidebar navigation */
        .sidebar {
            position: fixed;
            left: 0; top: 0; bottom: 0;
            width: var(--sidebar-width);
            background: var(--bg-secondary);
            border-right: 1px solid var(--border);
            overflow-y: auto;
            padding: 2rem 1rem;
            z-index: 100;
        }
        .sidebar h2 { font-size: 1rem; margin-bottom: 1rem; color: var(--accent); }
        .sidebar a {
            display: block; padding: 0.4rem 0.8rem; margin: 0.2rem 0;
            color: var(--text-secondary); text-decoration: none;
            border-radius: 4px; font-size: 0.875rem;
        }
        .sidebar a:hover { background: var(--accent); color: white; }
        .sidebar .phase-label {
            font-weight: 600; margin-top: 1rem; font-size: 0.75rem;
            text-transform: uppercase; letter-spacing: 0.05em;
            color: var(--text-secondary);
        }

        /* Main content */
        .main { margin-left: var(--sidebar-width); padding: 2rem 3rem; max-width: 900px; }

        h1 { font-size: 2rem; margin: 2rem 0 1rem; border-bottom: 2px solid var(--accent); padding-bottom: 0.5rem; }
        h2 { font-size: 1.5rem; margin: 1.5rem 0 0.75rem; color: var(--accent); }
        h3 { font-size: 1.2rem; margin: 1.2rem 0 0.5rem; }

        /* Tables */
        table {
            width: 100%; border-collapse: collapse; margin: 1rem 0;
            font-size: 0.9rem;
        }
        th, td { padding: 0.6rem 0.8rem; text-align: left; border: 1px solid var(--border); }
        th { background: var(--bg-secondary); font-weight: 600; }
        tr:hover { background: #f1f5f9; }

        /* Collapsible sections */
        details { margin: 1rem 0; border: 1px solid var(--border); border-radius: 6px; }
        summary {
            padding: 0.8rem 1rem; cursor: pointer; font-weight: 600;
            background: var(--bg-secondary); border-radius: 6px;
        }
        details[open] summary { border-bottom: 1px solid var(--border); border-radius: 6px 6px 0 0; }
        details > div { padding: 1rem; }

        /* Code blocks */
        pre {
            background: var(--bg-code); color: #cdd6f4; padding: 1rem;
            border-radius: 6px; overflow-x: auto; font-size: 0.85rem;
            margin: 0.5rem 0;
        }
        code { font-family: 'JetBrains Mono', 'Fira Code', monospace; }
        p code { background: var(--bg-secondary); padding: 0.15rem 0.4rem; border-radius: 3px; font-size: 0.85em; }

        /* Severity badges */
        .badge {
            display: inline-block; padding: 0.15rem 0.5rem; border-radius: 3px;
            font-size: 0.75rem; font-weight: 600; text-transform: uppercase;
        }
        .badge-critical { background: #fef2f2; color: var(--danger); }
        .badge-high { background: #fff7ed; color: #ea580c; }
        .badge-medium { background: #fefce8; color: #ca8a04; }
        .badge-low { background: #f0fdf4; color: var(--success); }

        /* Mermaid diagrams */
        .mermaid { margin: 1rem 0; text-align: center; }

        /* Print styles */
        @media print {
            .sidebar { display: none; }
            .main { margin-left: 0; max-width: 100%; }
            details { break-inside: avoid; }
            pre { white-space: pre-wrap; }
        }
    </style>
</head>
<body>
    <nav class="sidebar">
        <h2>Discovery Report</h2>
        <span class="phase-label">Phase 1: Analyst</span>
        <a href="#discovery">Codebase Discovery</a>
        <span class="phase-label">Phase 2: PM</span>
        <a href="#business">Business Context</a>
        <span class="phase-label">Phase 3: Architect</span>
        <a href="#architecture">System Design</a>
        <span class="phase-label">Phase 4: Scrum Master</span>
        <a href="#planning">Work Breakdown</a>
        <span class="phase-label">Phase 5: Dev</span>
        <a href="#implementation">Implementation Guide</a>
    </nav>

    <main class="main">
        <!-- PHASE CONTENT GOES HERE -->
        <!-- Each phase is an <section> with an id matching the sidebar links -->
    </main>

    <script>
        mermaid.initialize({
            startOnLoad: true,
            theme: 'neutral',
            securityLevel: 'loose'
        });
    </script>
</body>
</html>
```

## Markdown Report Template

```markdown
# Brownfield Discovery Report: [Project Name]
**Generated:** [Date]
**Codebase:** [Repo URL or path]
**Tech Stack:** [Primary stack summary]

---

## Table of Contents
1. [Codebase Discovery (Analyst)](#phase-1-codebase-discovery)
2. [Business Context (PM)](#phase-2-business-context)
3. [System Design (Architect)](#phase-3-system-design)
4. [Work Breakdown (Scrum Master)](#phase-4-work-breakdown)
5. [Implementation Guide (Dev)](#phase-5-implementation-guide)
6. [CLAUDE.md](#claudemd)

---

## Phase 1: Codebase Discovery
[Content from 01-analyst-discovery.md]

## Phase 2: Business Context
[Content from 02-pm-business-context.md]

## Phase 3: System Design
[Content from 03-architect-system-design.md]

## Phase 4: Work Breakdown
[Content from 04-sm-work-breakdown.md]

## Phase 5: Implementation Guide
[Content from 05-dev-implementation-guide.md]

## CLAUDE.md
[Content from CLAUDE.md]
```

## Conventions

- All Mermaid diagrams use `neutral` theme for consistency
- Tables use full-width formatting with left-aligned text
- Code blocks specify the language for syntax highlighting
- Severity badges use consistent color coding: Critical=red, High=orange, Medium=yellow, Low=green
- Collapsible sections wrap code examples longer than 20 lines
- Every section has a brief intro paragraph before diving into details
