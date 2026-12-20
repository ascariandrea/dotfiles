---
name: zsh
description: zsh shell gotchas when writing scripts, loops and one-liners — unquoted variables are not word-split (unlike bash), so loops over a list need parameter expansion or arrays. Trigger phrases: "zsh loop", "word splitting", "for loop over a list", "zsh script".
---

# zsh

## Word splitting

**zsh does not word-split unquoted variables** (unlike bash): `for x in $items`
iterates exactly once even when `$items` holds whitespace-separated words —
the classic "my loop only ran once" bug.

Rules:

- Default to quoting: `"$var"`.
- When splitting is intended, expand explicitly with a parameter-expansion flag:
  - `${=var}` — split on whitespace (IFS)
  - `${(z)var}` — split like a zsh command line
  - `${(f)var}` — split on newlines only
- Prefer zsh-native arrays for structured lists:

  ```zsh
  items=(a b c)
  for x in "${(@)items}"; do print "$x"; done
  ```

- `setopt shwordsplit` makes zsh split like bash; use it when porting bash
  scripts, not as a general default.
