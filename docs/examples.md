# Examples

What Spekko looks like in practice. The conversations are shortened, and the
questions, shown here as text, come as cards to click when the app has them.

| Example | Project | Mode |
|---|---|---|
| [A booking page for a salon](#a-booking-page-for-a-salon) | new | `result` |
| [A link shortener](#a-link-shortener) | new | `code` |
| [An order API nobody documented](#an-order-api-nobody-documented) | existing | `code` |
| [Questions over a company's documents](#questions-over-a-companys-documents) | existing, with the `ai` pack | `code` |

## A booking page for a salon

Someone who has never written code wants clients to book a time online.

```
You:    /spekko:init a page where clients of my salon book a time

Spekko: Two questions.
        1. Is there anything it must not do?
        2. Should I talk about the result only (recommended), or about the code too?

You:    clients can't see each other's bookings. only the result

Spekko: Ready. I would build it in this order:
          1. A client picks a free time and it appears in your list
          2. You open and close times
          3. The client gets a reminder
        Because names and phone numbers are personal, I will take extra care with
        who can see them.
        To start, type /clear, for a clean conversation, and then /spekko:do.

You:    /spekko:do
```

Personal data makes this first delivery **critical**, so the plan comes with a
rule:

```
Spekko: When this is ready, a client opens the page, sees the free times, picks one,
        leaves a name and phone, and you see it in your list.
        Rule: a client never sees another client's name, phone or time.
              What would break it: the page showing who took a time.
        Left out for now: cancelling, reminders, payment.
        One question: how do you open your list? I suggest a password only you know.

You:    ok, password

Spekko: It is open in the browser. All good, with one decision for you:
        - Anyone can book without confirming the phone. Simple for clients, but
          someone could book as a joke. Keep it, or ask for a code by message?
        Try it: pick 3 pm, leave a name, then open your list.
        Not checked: how it behaves with many people at the same time.
        A second agent checked it before you saw it, because it keeps names and phones.

You:    keep it. looks good

Spekko: Saved. To go back, just ask. Next: opening and closing times.
        A good moment for /clear: the work is in the project. Then /spekko:do goes on.
```

A week later:

```
You:    change the title to "Studio Lia"

Spekko: Small change, only a text: done and saved. The title is now "Studio Lia".
```

## A link shortener

A developer, an empty repository. `/spekko:init` asks what it is, confirms
`code` mode, picks TypeScript, Fastify and SQLite, says what the alternative
was, and opens the setup as a pull request.

```
You:    /spekko:do

Spekko: Medium: first version, it crosses every layer.

        Result: a long link becomes a short one that redirects.
        How we will see it: POST /links returns a code; GET /<code> answers 302.
        Files: src/server.ts, src/links.ts, src/db.ts, test/links.test.ts, CI.
        Data: links(code primary key, url, created_at).
        Dependencies: fastify, better-sqlite3 (no server to run).
        Left out: custom codes, click count, expiry.
        Question: codes of 7 letters and digits (recommended: 3.5 trillion), or shorter?

You:    ok
```

The plan is the first commit of `feat/short-links`. The build commits in steps
that work, each decision in the commit that makes it. Then the review, and the
demo:

```
Review: ready.
Decide
  1. The same URL sent twice gets two codes. Alternative: return the first one.
     Costly later, since codes are already shared. Recommendation: keep. Keep or change?
Read
  src/links.ts:18-31   only http and https are accepted; this is what stops javascript: links
Settled: 3 others. Not checked: behavior with two processes writing to the same file.

Run: npm run dev
1. curl -X POST localhost:3000/links -d '{"url":"https://example.com/a"}'  → {"code":"k3J9aQz"}
2. curl -i localhost:3000/k3J9aQz                                          → 302

How it was done: medium, a first version that crosses every layer. Called the
reviewer once, over the whole change. No qa: no rule here is critical.
```

"Keep. An invalid URL should answer 400, not 500." The note is applied, the step
is walked again, and "good" opens the pull request, with the review summary at
the top.

## An order API nobody documented

Five years of code, few tests. `/spekko:init` tests the commands it finds (one
does not work, and the config says so), writes a one-page map with the parts to
handle with care, and marks payments as critical.

**A small one:**

```
You:    the CSV export breaks when a name has a comma

Spekko: Small: one function, easy to undo.
        Done: names are quoted now, with a test that failed before. PR open: fix/csv-comma.
```

**A critical one:**

```
You:    allow partial refunds

Spekko: Critical: it moves money.

        Result: support refunds part of an order, more than once, up to what was paid.
        Rules
          PAY-R1: the refunds of an order never add up to more than was paid.
                  Broken by: two refunds of 60 on an order of 100 at the same time.
          PAY-R2: a refund is recorded before the provider is called, and confirmed after.
        Today: POST /refunds only does full refunds, and no test covers it.
               I will pin that before changing it.
        Data: a new table, refunds; orders.refunded_at stays until every reader moves.
        Going back: the old route keeps working.
        Question: who may refund? Recommended: the role that does it today.
```

After the approval: the rules go to `spekko/specs/payments.md`, tests pin the
full refund as it is, the tests of both rules are written and fail, and only
then the code is written. The review starts with the payment code:

```
Review: ready, after one fix.
Fixed: two simultaneous refunds passed the limit; the order row is now locked.
Decide
  1. A provider timeout leaves the refund as "pending", and nobody is told.
     Alternative: retry every 10 minutes. Recommendation: change. Keep or change?
Read
  src/refunds/create.ts:40-72   the lock and the order of the two writes
Not checked: the real provider; the tests use its sandbox responses.

How it was done: critical, it moves money. Called qa for the tests of both rules,
before the code, and the reviewer once, starting with the payment code.
```

## Questions over a company's documents

An existing app gets an assistant that answers from internal documents. The `ai`
pack is turned on, because a model's answers are measured, not asserted.

```
You:    let employees ask questions about the policies

Spekko: Medium, with the ai pack.

        Result: an employee asks, and gets an answer with the document it came from.
        What it must get right
          DOCS-AC1: metric faithfulness >= 0.9 on eval "policies-v1"
          DOCS-AC2: metric refusal_rate >= 0.95 on eval "policies-unanswerable"
        New: 40 questions with answers, written from the public policies.
        Question: the evaluation calls a paid model, about 80 calls per run. May I run it
        once at the end?
```

The demo shows the numbers and examples:

| Criterion | Before | After | Threshold | |
|---|---|---|---|---|
| DOCS-AC1 faithfulness | no baseline | 0.93 | 0.90 | pass |
| DOCS-AC2 refusal rate | no baseline | 0.97 | 0.95 | pass |

The next change of the prompt is a change of behavior: it runs the same
evaluation and shows these values under "Before".
