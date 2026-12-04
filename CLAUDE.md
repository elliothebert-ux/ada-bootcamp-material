# Instructions for Claude: BrightRoof bootcamp org setup

You're helping an ADA (Agentic Delivery Architect) set up their Salesforce orgs for the NeuraFlash ADA Bootcamp project, BrightRoof Solar. The steps are in `SETUP.md`. Follow them in order.

## How to work

- Work through `SETUP.md` one step at a time. After each step, report what ran and what the check showed, then go on. Stop and ask only when a step fails or needs the person (signup, browser login, Setup clicks).
- Use the aliases `br-prod`, `br-test` and `br-uat` exactly. ADF and the course material expect them.
- Do every deploy through the `nf-deploy` agent from the nf-delivery plugin, using the source directories `SETUP.md` names. Never deploy with a hand-built package or from another folder.
- Never run the seed script, or any data change, against an org other than these three.
- Change nothing in `baseline/` during setup. It's the client's existing configuration, deliberately as the client left it. Whether it needs to change is part of the project, decided later through ADF intents. If a baseline deploy fails, report the error. Don't edit the metadata to get it through.
- The checks are read-only: `scripts/check-ai.sh` and `scripts/check-org.apex`. Run them as often as needed.
- Report results in plain words, with one table per org at the end of step 7. Don't say a step worked unless its check passed.

## What's in this repo

| Path | What it is |
|---|---|
| `SETUP.md` | The setup steps, checks and troubleshooting |
| `config/scratch-def.json` | Scratch org definition: Enterprise edition, Agentforce, Quotes and Entitlements on |
| `config/scratch-def-no-ai.json` | The same without Agentforce. Only when the first fails on `Einstein1AIPlatform` |
| `org-settings/` | Settings for br-prod: Quotes, Entitlements, flows deploy as active |
| `baseline/` | BrightRoof's existing Service Cloud configuration (the client's code) |
| `scripts/seed-data.apex` | Seed data: accounts, contacts, existing cases, product packages. Safe to rerun |
| `scripts/check-org.apex` | Org, baseline and seed checks, printed as `CHECK <name> PASS, FAIL or INFO - <detail>` |
| `scripts/check-ai.sh` | Whether Einstein generative AI and Agentforce are on in an org |

## Limits to keep in mind

- A Developer Edition Dev Hub allows 3 active scratch orgs and 6 new ones in 24 hours. Don't create scratch orgs that `SETUP.md` doesn't ask for.
- Scratch orgs last at most 30 days. Create them with `--duration-days 30`.
- br-prod has few user licenses (a Developer Edition has 4 Salesforce licenses, 2 already used). Create test users for personas in the scratch orgs, not in br-prod.
- Everything here is fictional training data. Don't add real customer data, real people's details or credentials to any org or file.
