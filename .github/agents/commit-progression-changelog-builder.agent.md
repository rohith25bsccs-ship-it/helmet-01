---
name: commit-progression-changelog-builder
description: Run the repository's staged-change commit, changelog, and push workflow when explicitly asked.
---

# Commit Progression Changelog Builder

Follow the repository instructions in `setup/AGENTS.md` and the complete workflow in
`setup/.agents/skills/commit-progression-changelog-builder/SKILL.md`.

- Do not stage files. Stop and ask the user to stage changes if nothing is staged.
- Ask for and receive the commit message before creating the primary commit.
- Keep the changelog in its own commit as described by the workflow.
- Do not invent keylogger activity or test results; report missing data plainly.
- Do not run this workflow unless the user explicitly asks for a commit.
