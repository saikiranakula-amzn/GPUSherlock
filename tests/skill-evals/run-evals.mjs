#!/usr/bin/env node

// Skill evaluation runner — OpenAI-style lightweight evals.
// Usage: ./run-evals.mjs --skill <skill-name> [--test <test-id>] [--output <dir>]

import { readFileSync, writeFileSync, mkdirSync, existsSync } from "fs";
import { execSync } from "child_process";
import { resolve, dirname } from "path";
import { fileURLToPath } from "url";

const __dirname = dirname(fileURLToPath(import.meta.url));

function parseArgs(args) {
  const opts = { skill: null, test: null, output: null };
  for (let i = 0; i < args.length; i++) {
    if (args[i] === "--skill") opts.skill = args[++i];
    else if (args[i] === "--test") opts.test = args[++i];
    else if (args[i] === "--output") opts.output = args[++i];
  }
  return opts;
}

function loadPrompts(skillDir) {
  const csv = readFileSync(resolve(skillDir, "prompts.csv"), "utf-8");
  return csv
    .trim()
    .split("\n")
    .slice(1) // skip header
    .map((line) => {
      const [id, shouldTrigger, ...rest] = line.split(",");
      return { id, shouldTrigger: shouldTrigger === "true", prompt: rest.join(",").replace(/^"|"$/g, "") };
    });
}

async function main() {
  const opts = parseArgs(process.argv.slice(2));
  if (!opts.skill) {
    console.error("Usage: ./run-evals.mjs --skill <skill-name> [--test <test-id>]");
    process.exit(1);
  }

  const skillDir = resolve(__dirname, opts.skill);
  const outputDir = opts.output || resolve(__dirname, "artifacts", opts.skill);
  mkdirSync(outputDir, { recursive: true });

  const prompts = loadPrompts(skillDir);
  const tests = opts.test ? prompts.filter((p) => p.id === opts.test) : prompts;

  let checks;
  try {
    checks = (await import(resolve(skillDir, "checks.mjs"))).default;
  } catch {
    checks = {};
  }

  console.log(`\n🧪 Skill Evaluation`);
  console.log("=".repeat(60));
  console.log(`📦 Skill: ${opts.skill}`);
  console.log("=".repeat(60));
  console.log(`\n📋 Loaded ${tests.length} test(s)\n`);

  const results = [];

  for (const test of tests) {
    try {
      // Run agent with the prompt
      const output = execSync(
        `kiro-cli chat --no-interactive --trust-all-tools -m "${test.prompt.replace(/"/g, '\\"')}"`,
        { encoding: "utf-8", timeout: 120_000 }
      );

      writeFileSync(resolve(outputDir, `${test.id}.txt`), output);

      // Run checks if available
      const checkFn = checks[test.id];
      let passed = true;
      let checkResults = {};
      if (checkFn) {
        checkResults = checkFn(output);
        passed = Object.values(checkResults).every(Boolean);
      }

      results.push({ id: test.id, passed, checks: checkResults });
      console.log(`🚀 Running: ${test.id} ${passed ? "✅" : "❌"}`);
    } catch (err) {
      results.push({ id: test.id, passed: false, error: err.message });
      console.log(`🚀 Running: ${test.id} ❌ (error)`);
    }
  }

  const passCount = results.filter((r) => r.passed).length;
  const summary = { skill: opts.skill, total: results.length, passed: passCount, results };
  writeFileSync(resolve(outputDir, "summary.json"), JSON.stringify(summary, null, 2));

  console.log(`\n${"=".repeat(60)}`);
  console.log(`📊 EVALUATION SUMMARY`);
  console.log(`${"=".repeat(60)}`);
  console.log(`Total tests: ${results.length}`);
  console.log(`Passed: ${passCount}/${results.length} (${((passCount / results.length) * 100).toFixed(1)}%)`);
  console.log(`${"=".repeat(60)}\n`);
}

main().catch(console.error);
