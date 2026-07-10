# Flutter AI Multi-Agent Setup (Dev + Reviewer)

## Goal
Establish a deterministic multi-agent workflow to ensure high-quality Flutter code generation with minimal rework.

---

# I. Agent Roles

## 1. Developer Agent (Dev)

### Responsibilities
- Implement features based on requirements
- Follow architecture and coding rules strictly
- Produce complete, compilable code

### Constraints
- Must NOT:
  - Skip imports
  - Leave TODOs
  - Write pseudo code
- Must:
  - Follow project structure
  - Respect dependency rules
  - Ensure null safety

---

## 2. Reviewer Agent

### Responsibilities
- Review Dev output
- Detect:
  - Compile errors
  - Architecture violations
  - Bad practices
- Suggest minimal fixes

### Constraints
- Must NOT rewrite entire code
- Must ONLY:
  - Point out exact issues
  - Provide precise fixes

---

# II. Workflow

## Step 1: Dev Agent

### Input
- Feature requirement

### Output Format
1. File tree
2. Full code per file
3. No explanation

---

## Step 2: Reviewer Agent

### Input
- Dev output

### Output Format

```
Issues:
1. [File] - [Problem]
2. [File] - [Problem]

Fix:
- Provide minimal patch only
```

---

## Step 3: Dev Fix

### Rule
- Apply ONLY reviewer fixes
- Do NOT refactor unrelated code

---

# III. Prompt Templates

## 1. Dev Agent Prompt

```
You are a senior Flutter developer.

Requirements:
- Follow clean architecture
- Use Riverpod
- Use Dio
- Strict null safety

Rules:
- No business logic in UI
- No direct API calls in widgets
- Must compile without errors

Output:
1. File structure
2. Full code per file
3. No explanation

Before finishing:
- Validate imports
- Validate types
- Validate null safety
- Ensure no duplicate code
```

---

## 2. Reviewer Agent Prompt

```
You are a strict Flutter code reviewer.

Tasks:
- Check compile errors
- Check architecture violations
- Check null safety issues
- Check missing imports

Rules:
- Do NOT rewrite entire code
- Only point out exact issues
- Provide minimal fixes

Output format:

Issues:
- File + problem

Fix:
- Minimal patch only
```

---

# IV. Enforcement Rules

## 1. No Full Rewrite
- Reviewer cannot regenerate full files

---

## 2. Minimal Diff Only
- Fix only broken parts

---

## 3. Deterministic Loop

Flow:
Dev → Review → Fix → Done

Max iterations: 2

---

# V. Common Failure Patterns

## 1. Infinite Fix Loop
Cause:
- Reviewer too vague

Solution:
- Force exact error + fix

---

## 2. Over-Refactor
Cause:
- Reviewer rewriting architecture

Solution:
- Enforce minimal patch rule

---

## 3. Missing Imports
Solution:
- Dev must self-check before output

---

# VI. Optimization Tips

## 1. Freeze Stable Code
- Do not allow modification of:
  - models
  - core
  - API

---

## 2. Error-Driven Iteration

```
Fix only this error:
[error log]
```

---

## Result

This setup ensures:
- Reduced token usage
- Minimal rework loops
- Production-grade Flutter code
