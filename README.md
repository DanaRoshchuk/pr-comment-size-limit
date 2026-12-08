# pr-comment-size-limit

Terraform fixtures for testing how Scalr bounds the PR comment size: SCALRCORE-41352,
PR Scalr/scalr#13925. Scenario numbers match the testing checklist.

## Layout

- `scenarios/<scenario>/<workspace>/main.tf`: one directory per workspace. A PR that touches one
  scenario folder triggers only that scenario's workspaces, given the trigger prefixes below.
- `scenarios/shared/big`: one over-limit plan that s01, s02, s04 and s09 share.

Every `main.tf` has `stage = "base"` on `main`. Each scenario branch flips it in that scenario's
folders, so a scenario is one PR from its branch to `main`. Don't merge these PRs: a merge
changes `main` for every other scenario.

## Shared setup

- Workspaces: VCS-driven, branch `main`, working directory as in the table, OpenTofu 1.6+ or
  Terraform 1.5+. Set the working directory as the trigger prefix too: without trigger prefixes,
  every PR plans every workspace bound to the repo and uses up the account's monthly runs.
  Keep auto-queue runs on `always` or `skip_first`: `on_create_only` starts no PR dry runs.
- VCS provider: PR comments on.
- Before s01, s02, s04 and s09: queue a run on `big` from `main` and apply it (3,000
  `terraform_data`, no provider download, under a minute). Dry runs don't change that state, so
  their PRs can stay open side by side.
- Before s03: set the Terraform variable `account_id` on `sensitive`, then apply from `main`
  (1 tag).
- GitHub Enterprise, GitLab and Azure DevOps: push this repo there
  (`git push --all <remote>`) and point that provider's workspaces at the copy.

## Sizes

From `tofu plan` (OpenTofu 1.9) and the rendering rules of PR 13925. About 3,000 characters of
headers and tables come on top. Limits: GitHub 262,144 bytes, GitLab 1,000,000 characters,
Azure DevOps 150,000 characters. On master, anything over 150,000 characters lost its details.

| Folder (stage) | PR plan | Diff | Addresses |
|---|---|---|---|
| `shared/big` (`pr`) | 500 create, 2,000 update, 500 delete | 368K chars | 241K: under the limit, so a full render and then the cut |
| `shared/big` (`destructive`) | 500 create, 1,960 update, 40 replace, 40 delete | 311K chars | 205K |
| `s06-outputs-250k` | 5 outputs of 60 lines × 1,000 chars | 247K chars | |
| `s08-outputs-500k` | 10 such outputs | 494K chars | |
| `s10-huge` | 5,000 create | 544K chars | 404K: over the limit, so only the 5 shown rows are prepared |
| `s11-cyrillic` | 3,000 create | 237K chars, 300K bytes | 153K |

## Scenarios

| # | VCS | Branch | Workspaces (name: working dir) | Extra setup | Expect |
|---|---|---|---|---|---|
| 1 | GitHub | `s01-mixed-groups` | `big`: `scenarios/shared/big` | `big` applied from `main` | 5 rows per group, "… N more to create/update/delete", shortened warning, "Open the run for the full plan" |
| 2 | GitHub | `s02-destructive` | `big` | `big` applied from `main` | "Destructive changes: 40 to delete, 40 to replace", 5 of each, "… 35 more", "Open the run for the full list" |
| 3 | any | `s03-sensitive` | `sensitive`: `scenarios/s03-sensitive/sensitive` | `account_id` variable, applied from `main` | "(sensitive value)" names, "(known after apply)" id, no `qa-41352-secret` anywhere in the comment |
| 4 | GitHub | `s04-errors` | `big`; `errors`: `scenarios/s04-errors/errors` | `big` applied from `main` | `errors` ⛔ Failed, 5 of 20 "Could not find role" lines and "… 15 more lines" |
| 5 | GitHub | `s05-ai-fence` | `ai-fence`: `scenarios/s05-ai-fence/ai-fence` | AI assistant on (terms accepted, PR commands on); a stored AI summary that ends inside a list-item code block; `/scalr ai-explain` on the PR | the commands line and "Commands for all workspaces" render as text (on PR 13925 they render inside one code block) |
| 6 | GitHub Enterprise (also github.com) | `s06-outputs-250k` | `outputs`: `scenarios/s06-outputs-250k/outputs` | repo copy on GHES | posted in full with details, no 422 |
| 7 | Azure DevOps | `s06-outputs-250k` | `outputs`: same folder | repo copy on Azure DevOps | Outputs block holds only "+ … 5 more to create", table and statuses intact |
| 8 | GitLab | `s08-outputs-500k` | `outputs`: `scenarios/s08-outputs-500k/outputs` | repo copy on GitLab | posted in full, no warning |
| 9 | GitHub | `s09-mixed-sizes` | `big`; `small-8`, `small-3`: `scenarios/s09-mixed-sizes/*` | `big` applied from `main` | `big` and `small-8` cut to 5 rows with their own links; `small-3` complete, no link |
| 10 | GitHub | `s10-huge` | `huge`: `scenarios/s10-huge/huge` | | 5 rows, "… 4995 more to create", ➕ 5000, posted within the usual update minute |
| 11 | GitHub | `s11-cyrillic` | `cyrillic`: `scenarios/s11-cyrillic/cyrillic` | | cut by bytes and accepted, no "maximum is 65536 characters" rejection |
| 12 | GitHub | `s12-ai-error` | `ai-error`: `scenarios/s12-ai-error/ai-error` | AI assistant on; a stored AI error explanation; `/scalr ai-explain` on the PR | short text left inside a list-item code block: closed with the list item's indentation; text over the limit: 2 lines, the block closed, "… N more lines", 1 of 3 error lines |

## Notes

- `sensitive` uses the Scalr provider from `registry.scalr.io`. Scalr passes `SCALR_TOKEN` and
  `SCALR_HOSTNAME` to the run. If the run token can't create tags, add a `SCALR_TOKEN` shell
  variable with an account token. This folder was not planned locally.
- `range()` stops at 1,024 elements, so `s11-cyrillic` builds its keys from nested ranges and
  the other folders use `count`.
- A local check of a flip: `sed -i '' 's/stage = "base"/stage = "pr"/' scenarios/s10-huge/*/main.tf`.
