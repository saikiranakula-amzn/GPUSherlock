# Skill Evaluations

Lightweight, OpenAI-style evaluations for testing individual skills in isolation.

## Running

```bash
# All tests for a skill
./run-evals.mjs --skill example-skill

# Single test
./run-evals.mjs --skill example-skill --test test-01

# Custom output directory
./run-evals.mjs --skill example-skill --output ./my-results
```

## Adding a New Skill Eval

1. Create a directory: `<skill-name>/`
2. Add `prompts.csv` with test cases:
   ```csv
   id,should_trigger,prompt
   test-01,true,"Describe the problem scenario"
   test-02,false,"Something the skill should NOT handle"
   ```
3. Add `checks.mjs` with deterministic check functions:
   ```javascript
   export function test01(outputText, events = []) {
     return {
       check_name: /pattern/i.test(outputText),
     };
   }
   export default { "test-01": test01 };
   ```

## Structure

```
skill-evals/
├── run-evals.mjs          # Eval runner
├── <skill-name>/
│   ├── prompts.csv        # Test prompts
│   └── checks.mjs         # Deterministic checks
├── lib/                   # Shared utilities
├── artifacts/             # Test outputs (gitignored)
└── reports/               # Generated reports
```
