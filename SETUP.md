# BrightRoof Solar org setup

Sets up the three Salesforce orgs an ADA uses for the bootcamp project. BrightRoof Solar is a fictional company; every name, address and price in this repo is invented.

| Alias | What it is | Role in the project |
|---|---|---|
| `br-prod` | Your Developer Edition org, with Agentforce | BrightRoof's live org. Stands in for production, and is also your Dev Hub |
| `br-test` | Scratch org | The test org: builds are deployed and tested here |
| `br-uat` | Scratch org | User acceptance testing |

All three start the same way: org settings, then BrightRoof's existing Service Cloud setup (the `baseline/` folder), then seed data. The new work in the SOW is built later, through ADF. None of it goes in by hand.

**When to do this:** in the days just before the bootcamp, so the scratch orgs are fresh. They last 30 days.

## Who does what

Steps marked **(you)** need a browser and your own login. Claude does everything else and reports back after each step.

## Before you start

- Salesforce CLI installed and up to date (`sf update`). `sf --version` shows `@salesforce/cli/2.x`.
- Git, and this repo cloned. Run Claude Code from the repo's root folder.
- The nf-delivery plugin is installed in Claude Code. Claude uses its `nf-deploy` agent for every deploy.

## Step 1. Developer Edition org (you)

1. Sign up for a Salesforce Developer Edition org that includes Agentforce, from developer.salesforce.com. Use your work email. Don't reuse an org you already use for other work.
2. Turn on Dev Hub: **Setup → Dev Hub → Enable Dev Hub**.
3. Tell Claude you're ready. Claude runs this, and you log in in the browser window that opens:

```
sf org login web --alias br-prod --set-default-dev-hub
```

**Check:** `sf org list` shows `br-prod` marked as the default Dev Hub.

## Step 2. Check br-prod before changing it

```
scripts/check-ai.sh br-prod
sf apex run --target-org br-prod --file scripts/check-org.apex
```

Read the `CHECK` lines (in the Apex output they come after `USER_DEBUG`).

- `einstein-generative-ai` and `agentforce` must be `PASS`. If either fails, see [Agentforce is off](#agentforce-is-off) before going on.
- `quotes-enabled`, and everything starting `baseline-` or `seed-`, fails at this point. That's expected; the next steps fix them.

## Step 3. Deploy org settings and the baseline to br-prod

Use the `nf-deploy` agent. br-prod is a Developer Edition, so it deploys directly.

1. Deploy `org-settings/`. This turns on Quotes and Entitlements, and lets flows deploy as active.
2. Deploy `baseline/` and run its own tests (`CaseTriggerHandlerTest`). br-prod is a production-type org, so Apex needs passing tests to deploy. Running only the baseline's tests keeps other code already in the org out of the way.

```
sf project deploy start --target-org br-prod --source-dir org-settings
sf project deploy start --target-org br-prod --source-dir baseline --test-level RunSpecifiedTests --tests CaseTriggerHandlerTest
```

**Check:** both deploys succeed, and the tests in `CaseTriggerHandlerTest` pass.

## Step 4. Create the scratch orgs

```
sf org create scratch --definition-file config/scratch-def.json --alias br-test --duration-days 30 --target-dev-hub br-prod --wait 15
sf org create scratch --definition-file config/scratch-def.json --alias br-uat --duration-days 30 --target-dev-hub br-prod --wait 15
```

- A Developer Edition Dev Hub allows 3 active scratch orgs and 6 new ones a day. Don't create spares.
- If creation fails because of `Einstein1AIPlatform`, see [Agentforce is off](#agentforce-is-off).

## Step 5. Deploy the baseline to both scratch orgs

The scratch definition already turns on the org settings, so only the baseline is deployed. Use `nf-deploy`.

```
sf project deploy start --target-org br-test --source-dir baseline
sf project deploy start --target-org br-uat --source-dir baseline
```

## Step 6. Seed data in all three orgs

For each of `br-prod`, `br-test` and `br-uat`:

```
sf org assign permset --name Service_Desk_Power --target-org <alias>
sf apex run --target-org <alias> --file scripts/seed-data.apex
```

**Check:** the output has `SEED done - 12 accounts, 12 contacts, 24 cases, 7 products`. A second run prints `SEED skipped` and changes nothing.

The seed data is a starting point for testing and demos. The SOW has no data migration (SOW 3.1). Don't build anything that depends on specific seed records.

## Step 7. Check all three orgs

For each alias:

```
scripts/check-ai.sh <alias>
sf apex run --target-org <alias> --file scripts/check-org.apex
```

Claude then gives you one table: org, then every check with PASS, FAIL or INFO. Everything should pass, apart from `agentforce` and `einstein-generative-ai` in a scratch org made with the no-AI fallback.

## Step 8. Your project folder in Google Drive

Your project is named after your bootcamp Slack channel, for example `ada-01-bootcamp`. Your project documents live in a Google Drive folder with exactly that name. It holds the SOW, the change order and the client call notes, which are the project artifacts you work from.

Claude needs the Google Drive connector for this step (Claude settings → Connectors → Google Drive).

1. Ask the person for their bootcamp Slack channel name. Use it exactly as written, lowercase with hyphens, for example `ada-01-bootcamp`.
2. Look in their Drive for a folder with that name that they own. If there is one, use it. If not, create it in My Drive.
3. List every file in the source folder **Capstone Material**: https://drive.google.com/drive/folders/1FLDb2Oa-3EKodYJfZFt5RoiJ8RwHfjdR (folder id `1FLDb2Oa-3EKodYJfZFt5RoiJ8RwHfjdR`). If it has subfolders, recreate each one inside the project folder, with the same name, and copy its files into it.
4. Copy each file into the project folder with the same title. Skip any file that's already there with the same title, so running this step again copies only what's missing.
5. Check that the project folder has the same number of files as the source folder, and give the person the folder's link.

Copies are yours to edit; the source folder stays unchanged. If you can't open the source folder, ask your facilitator for access. Don't make your own copies of anything shared with you some other way.

When ADF onboarding asks for the project's documents, give it this folder's link.

## Step 9. Put the client's existing code in your code repo

The `baseline/` folder is BrightRoof's existing Service Cloud configuration, built by a previous contractor. In the project it lives in the client's code repository.

1. Create your code repo, named `<your-channel-name>-salesforce` (for example `ada-01-bootcamp-salesforce`). Copy into it `baseline/`, `sfdx-project.json` and `.forceignore`, and rename `baseline` to `force-app` (update `sfdx-project.json` to match).
2. Commit it as one commit: "BrightRoof existing configuration".
3. Push it, and give its address to ADF onboarding as the code repo.

Don't fix or change anything in it during setup. What's in it, and whether it can stay as it is, is part of the project.

## Step 10. Tell ADF about the orgs

During ADF onboarding (`onboard-project`), confirm the org table like this:

```
Org · Type · What we may do · Who says yes · Needed first · UAT
br-test · scratch · build and test (the test org) · announced · - · -
br-uat · scratch · deploy approved waves · the PM · br-test · users test here
br-prod · production · deploy after checks · the ADA · UAT sign-off, a passing validation · -
Where our part ends: production.
```

br-prod is a Developer Edition, so onboarding only suggests it for production. Say "production is br-prod" to confirm it. In the bootcamp it plays BrightRoof's live org, so the production gate applies to it like a real production org.

## Troubleshooting

### Agentforce is off

- **In br-prod:** check that the org was created through the Developer Edition signup that includes Agentforce. In **Setup → Einstein Setup**, turn on Einstein, then go to **Setup → Agentforce Agents** and turn on Agentforce. Run `scripts/check-ai.sh br-prod` again.
- **In a scratch org:** if creation fails on `Einstein1AIPlatform`, create both scratch orgs with `config/scratch-def-no-ai.json` instead, and tell your facilitator. The main SOW doesn't need Agentforce. Only the change order does.

### A deploy fails on CaseStatus or the Support record type

The org has cases using a status value the baseline doesn't list. The baseline lists the values new Developer Edition orgs come with (New, Working, Escalated, On Hold, Closed). An org you've used before may have others. Report the value to your facilitator rather than editing the baseline.

### "The specified org br-prod is not a Dev Hub"

The CLI records whether an org is a Dev Hub when you log in. If you logged in before turning on Dev Hub, log in again: `sf org login web --alias br-prod --set-default-dev-hub`.

### Scratch org limit reached

`sf org list` shows the active scratch orgs. Delete one you don't need: `sf org delete scratch --target-org <alias>`.

### The seed script fails

Check that the baseline deployed (step 3 or 5), and that `Service_Desk_Power` is assigned to you (step 6).
