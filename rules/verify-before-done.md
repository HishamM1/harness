Before saying something works or is done, run the smallest check that exercises the changed behaviour: a focused test, or a build/typecheck of the touched package. A route listing or a successful compile proves wiring, not behaviour; say which one you ran.

- Don't start a run expected to take more than ~2 minutes; ask the user to run it, or follow the project's memory (e.g. push and let CI run it).
- Never send mutating requests to shared or dev servers just to verify.
- If you can't verify it, say "unverified" and why, in one line.
