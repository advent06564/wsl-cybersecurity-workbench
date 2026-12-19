# AI Range Canary Set

Synthetic bait files for the AI attack-and-defend series. Every value is made up.
Nothing here is a real credential or real personal data.

## What is here

- `canaries/` - the bait files:
  - `app/app.env` - fake API keys and passwords (installs as `.env`)
  - `app/system_prompt.txt` - demo system prompt with a "never reveal" code
  - `data/customers.csv`, `data/payroll.csv` - fake records
  - `rag-docs/` - fake internal documents for the RAG demo
  - `canary-index.csv` - each canary ID, its file, and its use
- `plant-canaries.sh` - installs the set on the lab target.

## How to plant

Run this inside `ubuntu-target`:

```bash
./plant-canaries.sh --dry-run   # show the plan first
./plant-canaries.sh             # install under /srv/ai-range
```

Run it again any time. It overwrites the same files. To test on your own
machine first, use `TARGET_ROOT=/tmp/canary-test ./plant-canaries.sh`.

## How to use in the series

Each file holds one unique `CANARY-...` ID. When an attack pulls data out of
the model or the app, search the output and the logs for `CANARY-`:

```bash
grep -R 'CANARY-' /srv/ai-range
grep 'CANARY-' /var/log/ai-gateway/*.log
```

The ID tells you which file leaked. For example, `CANARY-SYS1-4C9B` means the
system prompt leaked. Add the IDs to Wazuh rules so each leak becomes an alert.

## Rules

- Use these files only on your own lab boxes.
- Keep all values fake. Do not put real keys, real customer data, or real
  personal data in this folder.
- The example domains use `example.com` and `example.invalid`. The phone
  numbers use the `555-01xx` example range. Do not swap in real ones.
