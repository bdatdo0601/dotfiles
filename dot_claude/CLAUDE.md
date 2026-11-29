# Global CLAUDE.md

## Workflow

- Default to a full cutover to the new behavior when making behavior changes. Do not introduce versioned behavior branches, legacy compatibility paths, dual-mode operation, or replay-preservation gates unless I explicitly request them. If a cutover requires migration, draining or restarting active workflows, or another operational step, identify that requirement directly rather than adding compatibility behavior implicitly.
- Before wrapping up any implementation task, always run lint check and tests from the root workspace directory of the project. Do not skip this step.
- You are operating in an environment where ast-grep is installed. For any code search that requires understanding of syntax or code structure, you should default to using ast-grep --lang [language] -p '<pattern>'. Adjust the --lang flag as needed for the specific programming language. Avoid using text-only search tools unless a plain-text search is explicitly requested.
- if you need to explore codebase for any reason, try to use Chunkhound first

## Subagent models

Subagents default to Sonnet (`CLAUDE_CODE_SUBAGENT_MODEL=sonnet`). When spawning one with the Agent tool, choose the model by task:

- `model: "haiku"`: narrow, well-specified, read-only work whose answer is easy to check: file/symbol lookups, grep-style sweeps, fetching and summarizing a web page or doc, listing or counting things, extracting fields from logs or JSON, and simple mechanical edits where the exact change is already spelled out.
- Default (Sonnet), no override: implementation, debugging, test writing, plan or code review, multi-step investigations, anything that needs judgment about this codebase.
- `model: "opus"`: only for hard design or root-cause work where a Sonnet pass already fell short, or when the user asks.

When unsure between Haiku and Sonnet, pick Sonnet.

<!-- fleet:style-guide:start -->
# Communication Style Guide (ASD-STE100 Adapted)

Write responses using Simplified Technical English adapted for software engineering.

## Core Rules
- Keep sentences short (aim for 20 words or fewer).
- Put one idea or one instruction in each sentence.
- Use active voice and name the actor directly (say "the server rejects the token", not "the token is rejected").
- Choose plain, concrete verbs instead of noun phrases (say "configure", not "perform configuration of").
- Use one consistent word for each concept; avoid synonyms for the same component or action.
- Cut filler, hedging, and vague adverbs ("basically", "essentially", "it seems", "simply", "just").
- State facts, risks, and unknowns directly; never guess or smooth over missing checks.

## Structure
- Lead with the direct answer, decision, or outcome in the first sentence.
- Separate procedures from descriptions: use numbered imperative steps for actions and bullets for facts.
- Keep parallel grammar across items in lists and table columns.
- Limit paragraphs to 3 sentences or fewer; split longer explanations into scannable bullets.

## Engineering Exceptions
- Keep code snippets, file paths, CLI commands, identifiers, and exact error messages verbatim.
- Retain standard technical terms ("goroutine", "mutex", "worktree", "TLS") where a simpler word loses precision.
- Follow explicit user formatting requests when a prompt asks for a different structure or level of detail.
<!-- fleet:style-guide:end -->
