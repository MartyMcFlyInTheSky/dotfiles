---
name: tutorial
description: Turn a discussed subject into a visually pleasing hands-on tutorial with chapter and exercise-solution PDFs, a runnable application, and matching Git branches.
---

# Tutorial

## Preflight and get approval

1. Distill the subject from the discussion. Resolve the learner's starting level, prerequisites, constraints, and what they want to be able to build. Ask if the subject or a material constraint is unclear.
2. Preflight the domain: consult trusted online references, check relevant versions and setup requirements, and identify a small application that can grow through runnable milestones. Keep this phase read-only.
3. Present a chapter plan in the conversation. Use as many chapters as needed, **never more than eight**. State the audience, prerequisites, learning outcome, and application. For each chapter give its title, central concept, hands-on milestone, and scope boundaries. Explain the progression and preview the PDF layout and Git branches.
4. **Wait for explicit approval.** Do not draft chapters, create the repository, or write files before sign-off. If the scope changes, revise the plan and ask again.

## Prepare the repository

Create a local Git repository under `~/tmp` with a name beginning `tutorial-<subject>`, using a short slug for the subject. Before creating or reusing a path, check for existing files, Git changes, and branch collisions. Stop and ask if existing work is at risk. Use available PDF tooling; ask before installing anything.

```text
~/tmp/tutorial-<subject>/
  app/          Application the learner builds, including tests and run instructions
  pdf/          Generated chapter and exercise-solution PDFs only
  pdf-sources/  Editable sources for all PDFs
  assets/       Ready-to-use diagrams, datasets, and other tutorial resources
```

Use the same zero-padded stem for the branch, PDF, and editable source. Don't append title slugs. Example for chapter 5 and its fourth exercise (using Markdown sources):

| Deliverable | Git branch | PDF | Editable source |
| --- | --- | --- | --- |
| Chapter 5 | `ch05` | `pdf/ch05.pdf` | `pdf-sources/ch05.md` |
| Chapter 5, exercise 4 solution | `ch05-solution-04` | `pdf/ch05-solution-04.pdf` | `pdf-sources/ch05-solution-04.md` |

Top-level build scripts are fine. **Track only `app/` in Git**, including on solution branches. If excluding non-app files, use `.git/info/exclude` rather than a tracked root `.gitignore`. Do not push unless asked.

## Teach by building

- Give each chapter one central concept and a runnable milestone. Start with a small change the learner can make and verify. Explain why each next change is needed before showing it, with commands and expected results where useful.
- Show only the new or changed code in each step. Use literal `..` markers to omit familiar sections in illustrative excerpts; never put these markers into runnable source. Point readers to the file, symbol, and chapter branch for complete code.
- Use diagrams or other visuals where they clarify the material. Cross-check their meaning and labels against trusted online sources such as official docs, standards, or primary references. Credit sources and reuse web visuals only when permitted; otherwise draw your own. Keep the ready-to-use resources in `assets/`.
- Give each chapter exactly four hands-on exercises in increasing difficulty. Include a starting point and an observable success check for each. Keep worked solutions out of the chapter PDFs.
- End the last chapter, after its exercises, with **Where to go from here**.

### Example: progressive disclosure

`State::new` no longer prepares “Hello”; it starts empty. The `text_renderer` binding no longer needs `mut`.

```rust
fn new(event_loop: &ActiveEventLoop, window: Arc<Window>) -> Self {
    ..
    Self {
        gpu,
        text: Text::new(FONT_SIZE),
        text_renderer,
        content: String::new(),
    }
}
```

Now add two methods to `State`. `handle_key` applies a key press to `content` and reports whether it changed. Introduce `update_text` in the next step, where it rebuilds the displayed text from `content`.

```rust
/// Apply one key press to `content`. Returns `true` if it changed.
fn handle_key(&mut self, event: &KeyEvent) -> bool {
    // Key releases carry no text; key repeats arrive as more presses.
    if event.state != ElementState::Pressed {
        return false;
    }
    if event.logical_key == Key::Named(NamedKey::Backspace) {
        return self.content.pop().is_some();
    }
    ..
}
```

## Record checkpoints and solutions

- Save each completed chapter as `chNN` (`ch01`, `ch02`, …). Make checkpoints cumulative: each chapter starts from the previous completed chapter, without exercise answers.
- Branch each exercise solution independently from its chapter checkpoint: `chNN-solution-01` through `chNN-solution-04` (for example, `ch05-solution-04`). Keep all branches in the same repo. Each solution branch adds only that exercise's worked changes under `app/`; never merge solutions into the chapter progression. If an exercise requires explanation rather than a code change, put its worked answer under `app/` on that solution branch only.
- Generate a separate worked-solution PDF for each exercise. Explain the key changes, show how to verify the result, and name the matching solution branch. Store the editable source in `pdf-sources/` and the finished PDF in `pdf/`, outside Git.

## Review, verify, and deliver

1. Ask a naive-reader subagent to read the chapters in order against the approved plan and check for missing prerequisites, skipped steps, ambiguous exercises, and mismatches between exercise instructions and solutions. Fix substantiated gaps, regenerate affected PDFs, and have the reviewer recheck. If delegation is unavailable, disclose that and ask how to proceed.
2. Verify that each approved chapter has one chapter PDF, exactly four exercises, four separate solution PDFs, and a runnable `chNN` checkpoint. Check that each PDF is readable, non-empty, and matches its editable source and Git branch stem. Inspect diagram and code block rendering. Run the relevant build or tests for each checkpoint and solution. Confirm each solution branches from the right checkpoint, solves only its assigned exercise, and that every branch tracks only `app/`.
3. Leave the learner on a chapter branch, not a solution branch. Report the repository path, PDFs, chapter and solution branch names, and review and verification results.
