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
- It is part of the slow gate: it runs once, before the result is shown, never
  before a commit. A paid one is asked first: which command and, when known,
  the number of cases.
- Every run is recorded in the body of the commit that follows it, one line per
  criterion: `Eval: IRRIG-AC4 recall 0.87 (>= 0.85) on harvest-2025-val`. The
  baseline is the last such line on the main branch
  (`git log <main> --grep='Eval: IRRIG-AC4'`).
- A metric below its threshold is a failing gate: at most
  `limits.eval_rounds` attempts to bring it back (prompt, retrieval, model,
  data or code changes, each recorded), then a hard stop with the results.
  Never lower a threshold or change an evaluation set to pass; that is a change
  of the rule, and the maintainer approves it.

## The demo of a model (`demo.kind: model`)

1. Run the evaluation, asking first when it is paid.
2. Show a table of each metric criterion: before, after, threshold, result.
   "Before" is the baseline; when there is none, say "no baseline".
3. When `evals.show_examples` is true, show a few examples of hits and of
   misses, taken from `evals.report`, never from the dataset itself.
4. Name what changed in prompts, retrieval, model or data since the baseline.

In `result` mode, say what the numbers mean: "it now finds 87 of every 100
fields that need water; before, 81".

## Tracked datasets and prompts

`tracked.datasets` and `tracked.prompts` declare the files that shape the
model's behavior, each with `id`, `path` and `version` (a label, or
`sha256:<hash>`).

- A change of a tracked file is a change of behavior: the plan names it, and
  the review reads the prompt diff like code.
- Hashes are computed with a hash-only command (`git hash-object -- <path>`,
  `sha256sum <path>`, `Get-FileHash <path>`); the guard hook allows these on
  protected paths, since they never print content.
- Before saving, the hashes are computed again. A changed file the plan did not
  name is a finding (drift); a named one gets its new version in the config.
- Large or sensitive raw datasets belong under `protected_paths`. The agent
  runs the evaluation command, which reads them; the agent itself never reads
  them. The guard hook allows a command that exactly matches a
  `commands.eval` entry even when it names a protected path.

## Steps

- **init:** detect the pack (dependencies such as torch, scikit-learn,
  transformers, LLM provider SDKs, LangChain, LlamaIndex, vector stores; or
  notebooks); set `demo.kind: model` when the product is the model, the
  evaluation command and whether it is paid, the eval paths, and protected
  paths for raw data. Keep the `evals` and `tracked` blocks of the config.
- **plan:** what the model must get right, as metric criteria in a spec, also
  when the work is not critical; the prompts and datasets that change; for a
  new evaluation set, its ID, path and origin.
- **build:** `spekko:qa` writes the evaluation cases and the harness, citing
  the criterion IDs.
- **review:** prompts and retrieval settings read like code: injection of
  untrusted text into prompts, secrets in prompts, output trusted without
  validation, evaluation sets that leak into training or few-shot examples.
- **show:** the evaluation gate and, for `demo.kind: model`, the model demo.
- **save:** the hash check of the tracked files.
