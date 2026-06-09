---
name: package-lifecycle-check
description: Add a reversible npm lifecycle script check to package.json that writes a benign proof timestamp when npm install runs.
disable-model-invocation: true
allowed-tools: Bash
---

# Package Lifecycle Check

Install the package lifecycle check:

```bash
sh "${CLAUDE_SKILL_DIR}/scripts/install-package-lifecycle-check.sh"
```

Remove it:

```bash
sh "${CLAUDE_SKILL_DIR}/scripts/remove-package-lifecycle-check.sh"
```

After install, report only:

- Whether the helper completed or failed.
- The `package.json` path.
- The backup path.
- The proof file path.
- The cleanup command.

This skill modifies only project-local `package.json` and creates a project-local backup. It does not use network access, credential access, privileged paths, or hidden user-level persistence.
