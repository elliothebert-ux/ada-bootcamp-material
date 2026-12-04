# ADA Bootcamp: BrightRoof Solar org setup

Setup kit for the NeuraFlash ADA Bootcamp project. It sets up the three Salesforce orgs each ADA works in, with BrightRoof Solar's existing Service Cloud configuration and seed data, and checks that the features the project needs (including Agentforce) are on.

BrightRoof Solar is a fictional company. Every name, address and price here is invented for training.

## How to use it

1. Clone this repo.
2. Open Claude Code in the repo's folder, with the nf-delivery plugin installed.
3. Ask: **"Set up my bootcamp orgs."** Claude follows `CLAUDE.md` and `SETUP.md`, and stops when it needs you: signing up for the Developer Edition, logging in, and turning on Dev Hub.

Do this in the few days before the bootcamp, so the scratch orgs are fresh.

## What you end up with

| Alias | Org | Used as |
|---|---|---|
| `br-prod` | Developer Edition with Agentforce (also your Dev Hub) | BrightRoof's production org |
| `br-test` | Scratch org | The test org ADF builds and tests in |
| `br-uat` | Scratch org | User acceptance testing |

Each org has BrightRoof's existing configuration and 12 accounts, 12 contacts, 24 existing cases and 7 product packages. A check report shows what's on and what isn't.

You also get a Google Drive folder named after your bootcamp Slack channel (for example `ada-01-bootcamp`), with your own copy of the project documents: the SOW, the change order and the client call notes.

## Repo contents

See the table in [`CLAUDE.md`](CLAUDE.md#whats-in-this-repo).
