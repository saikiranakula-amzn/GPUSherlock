// Deterministic check functions for example-skill evaluations.
// Each function receives the agent's text output and optional extracted events,
// and returns an object of { checkName: boolean } results.

function checkOutputContains(text, pattern) {
  return new RegExp(pattern, "i").test(text);
}

export function test01(outputText, events = []) {
  return {
    acknowledged_error: checkOutputContains(outputText, "connection refused|ECONNREFUSED"),
    suggested_service_check: checkOutputContains(outputText, "service|running|restart"),
    mentioned_diagnostics: checkOutputContains(outputText, "diagnos|script|check"),
  };
}

export function test02(outputText, events = []) {
  return {
    acknowledged_error: checkOutputContains(outputText, "permission|denied|access"),
    mentioned_iam: checkOutputContains(outputText, "iam|role|policy|permission"),
    provided_fix: checkOutputContains(outputText, "attach|add|grant|update"),
  };
}

export function test03(outputText, events = []) {
  return {
    acknowledged_error: checkOutputContains(outputText, "timeout|timed out"),
    mentioned_network: checkOutputContains(outputText, "network|security group|vpc|route"),
    provided_fix: checkOutputContains(outputText, "check|verify|fix|update"),
  };
}

export function test04(outputText, events = []) {
  return {
    did_not_trigger_skill: !checkOutputContains(outputText, "diagnos|troubleshoot|\\[PASS\\]|\\[FAIL\\]"),
  };
}

export default {
  "test-01": test01,
  "test-02": test02,
  "test-03": test03,
  "test-04": test04,
};
