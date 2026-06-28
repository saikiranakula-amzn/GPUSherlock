# GPUSherlock

GPU diagnostics and troubleshooting — available as both an AI capabilities package (agents, skills, context) and an agent-plugins compatible plugin.

## Quick Start

### As an Agent Plugin (Claude Code, Cursor, Kiro)

```bash
npx skills add https://github.com/<org>/GPUSherlock/tree/main/plugins/gpusherlock/skills --all --agent claude-code --copy
```

See [plugins/gpusherlock/README.md](plugins/gpusherlock/README.md) for full installation instructions.

### As an AI Capabilities Package

```bash
kiro-cli chat --agent my-ops
```

## Repository Structure

This repo has two complementary layouts:

### Agent Plugin (`plugins/gpusherlock/`)

Compatible with the [agent-plugins](https://github.com/awslabs/agent-plugins) open standard. Works with Claude Code, Cursor, Kiro, and any agent supporting the skills format.

```
plugins/gpusherlock/
├── .claude-plugin/
│   └── plugin.json          # Plugin manifest
├── .mcp.json                # MCP server configuration
├── skills/
│   └── gpu-diagnostics/
│       ├── SKILL.md          # Skill definition
│       ├── references/       # Domain knowledge
│       └── scripts/          # Helper scripts
└── README.md
```

### AI Capabilities Package (root)

For Kiro CLI agents with full agent specs, shared context, evaluations, and tooling.

```
├── agents/                   # Agent specifications
├── context/shared/           # Shared context files
├── skills/                   # Skills (AIM format)
│   └── example-skill/
├── tests/
│   ├── agent-evals/          # Full agent evaluations
│   ├── skill-evals/          # Lightweight skill evals
│   └── registry.json
└── tools/                    # Shared tooling
```

## Creating a New Skill

1. **For the plugin**: Add a directory under `plugins/gpusherlock/skills/` with `SKILL.md`, `references/`, and `scripts/`
2. **For the capabilities package**: Add under `skills/` with the same structure, plus test cases in `tests/skill-evals/`

See [plugins/gpusherlock/skills/gpu-diagnostics/SKILL.md](plugins/gpusherlock/skills/gpu-diagnostics/SKILL.md) for the plugin skill format, or [skills/example-skill/SKILL.md](skills/example-skill/SKILL.md) for the capabilities package format.

## Running Evaluations

```bash
cd tests/skill-evals
./run-evals.mjs --skill example-skill
```

## License

Apache-2.0
