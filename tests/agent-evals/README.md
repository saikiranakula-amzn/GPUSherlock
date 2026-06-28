# Agent Evaluations

Full agent evaluations that test end-to-end behavior with multiple skills, tools, and context.

## Structure

```
agent-evals/
├── evals/                 # Eval definitions (one dir per eval)
│   └── example-eval/
│       ├── EVAL.ts        # Eval definition
│       └── PROMPT.md      # Prompt template
├── experiments/           # Experiment configs
└── scripts/               # Runner scripts
```

## Creating an Eval

1. Create a directory under `evals/` with your eval name
2. Add `PROMPT.md` with the prompt template
3. Add `EVAL.ts` with the evaluation logic
4. Register in `experiments/` for batch runs
