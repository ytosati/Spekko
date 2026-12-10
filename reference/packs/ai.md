# Pack: ai

For projects whose behavior depends on a model: machine learning, LLM
applications, retrieval-augmented generation (RAG), agents, classifiers. Enable
it with `ai` under `packs:` in `spekko/config.yaml`.

A model's behavior is measured, not asserted: the pack adds acceptance criteria
that are metrics, a slow evaluation gate, a demo that shows metrics, and
traceable datasets and prompts.

## Metric acceptance criteria

Besides Given/When/Then, an acceptance criterion may be a metric with a
threshold and an evaluation set:

```
- IRRIG-AC4 (IRRIG-R2): metric recall >= 0.85 on eval "harvest-2025-val"
- RAG-AC2 (RAG-R1): metric faithfulness >= 0.9 on eval "support-faq-v3"
- RAG-AC3 (RAG-R4): metric p95_latency_ms <= 1200 on eval "support-faq-v3"
```

Grammar: `metric <name> <op> <threshold> on eval "<dataset id>"`, where `<op>`
is one of `>=`, `<=`, `>`, `<`, `==`, the threshold is a number, and the dataset
ID is declared under `tracked.datasets`. The metric name is the one the eval
report uses. Units go in the name (`_ms`, `_pct`).

Typical metrics, as examples: accuracy, precision, recall, F1 and calibration
for classifiers; retrieval recall@k, MRR and context precision for retrieval;
faithfulness, answer relevance and refusal rate for generation; latency and
cost per request for any of them.

## The evaluation gate

- `commands.eval` lists the evaluation commands: each entry has `run` (the
  command) and `paid` (true when it calls a paid provider).
- It is part of the slow gate: it runs at Prove and at Close, never before a
  commit.
- A paid evaluation is asked before it runs when `paid-eval` is in
  `control.ask_on` (`/spekko:init` adds it when it detects an LLM SDK). The
  question says which command and, when known, the number of cases.
- Every run is recorded in the slice file under "Eval results": run label,
  acceptance criterion, metric, value, threshold, pass or fail, dataset
  version, date.
- A metric below its threshold is a failing gate: at most
  `limits.eval_rounds` attempts to bring it back (prompt, retrieval, model,
  data or code changes, each recorded), then a hard stop with the results.
  Never lower a threshold or change an evaluation set to pass; that is a spec
  change the maintainer approves.

## The demo of a model (`demo.kind: model`)

At Prove:

1. Run the evaluation (asking first when it is paid and `paid-eval` applies).
2. Show a table of each metric acceptance criterion: before, after,
   threshold, result. "Before" is the last recorded value on the main branch
   (the "Eval results" of the last closed slice that measured it); when there
   is none, say "no baseline".
3. When `evals.show_examples` is true, show a few examples of hits and of
   misses, taken from `evals.report`, never from the dataset itself.
4. Name what changed in prompts, retrieval, model or data since the baseline.

## Tracked datasets and prompts

`tracked.datasets` and `tracked.prompts` declare the files that shape the
model's behavior, each with `id`, `path` and `version` (a label, or
`sha256:<hash>`).

- A change of a tracked file is a change of behavior. The slice that makes it
  lists it under "Tracked artifacts" in its spec delta, and the review reads
  the prompt diff like code.
- Hashes are computed with a hash-only command (`git hash-object -- <path>`,
  `sha256sum <path>`, `Get-FileHash <path>`); the guard hook allows these on
  protected paths, since they never print content.
- `/spekko:close` recomputes the hashes. A changed file the slice did not list
  is a review finding (drift); a listed one gets its new version in the
  config, in the closing commit.
- Large or sensitive raw datasets belong under `protected_paths`. The agent
  runs the evaluation command, which reads them; the agent itself never reads
  them. The guard hook allows a command that exactly matches a
  `commands.eval` entry even when it names a protected path.

## Steps by skill

- **init:** detect the pack (dependencies such as torch, scikit-learn,
  transformers, LLM provider SDKs, LangChain, LlamaIndex, vector stores; or
  notebooks); propose `demo.kind: model` when the product is the model,
  `paid-eval` in `ask_on` when an LLM SDK is present, the evaluation command,
  the eval paths, and protected paths for raw data.
- **shape:** metric acceptance criteria for model behavior; "Tracked
  artifacts" in the delta; for a new evaluation set, its ID, path and origin.
- **build:** `qa` writes evaluation cases and the evaluation harness for
  metric criteria, citing their IDs; evaluations are not run per commit.
- **prove:** the evaluation gate and, for `demo.kind: model`, the model demo.
- **review:** prompts and retrieval settings read like code: injection of
  untrusted text into prompts, secrets in prompts, output trusted without
  validation, evaluation sets that leak into training or few-shot examples.
- **close:** the evaluation gate, the hash check of tracked files, and the
  results kept in the slice file.
- **trace:** an evaluation that cites an acceptance criterion's ID counts as
  coverage; the view also shows which criteria depend on which dataset, and
  tracked files no criterion uses.
