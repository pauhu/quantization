# Quantization: An Open Method

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd. Free to use, copy and adapt under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), with credit to Pauhu Ltd.

Quantization stores a trained model's numbers in fewer bits, so the model takes less memory and runs on smaller hardware.
It is a compression step. It has nothing to do with quantum computing. This method answers two questions. After shrinking
a model, how much quality was lost, measured on examples the model never saw? And is the shrunk model better than a
smaller model trained to the same size?

## The method

Work through the steps in order. A step that fails stops the run until its gap is fixed and recorded.

## 1. Fix the question

Write one short page: the task the model must do, the memory limit on the target device, and the quality floor it must keep.
Name the device. Date the page.

Accept when:

- the memory limit is a number in megabytes or gigabytes, not an adjective;
- the quality floor is a number on a named score, for each task type;
- the target device and its runtime version are written down.

## 2. Freeze a held-out set

Split the evaluation examples before any compression starts. Keep at least 300 examples per task type, and more where the
score varies a lot between runs. Store the set and its hash. Nobody tunes settings against this set.

Accept when:

- the set hash is recorded in the results folder;
- no held-out example appears in the training or calibration data, checked by exact match and by a normalised match
  (lower case, collapsed spaces);
- the set covers every task type listed in step 1.

## 3. Measure the original

Run the unmodified model on the held-out set with fixed prompts and fixed decoding settings. Record the score for each
task type, the average output length and the time per answer on the target device. Save every raw output, not only the
scores, so the scores can be recomputed later.

Accept when:

- a script regenerates the score table from the saved outputs and gets the same numbers;
- the decoding settings are written next to the table.

## 4. Quantize and measure again

Produce the shrunk version at each bit width you want to compare, for example 8-bit and 4-bit. Run the same held-out set
with the same prompts and the same decoding settings as step 3. Record the memory in use, the score per task type and the
time per answer.

Accept when:

- the table has one row per variant, and every row carries the same set hash;
- the memory figure was read on the target device, not estimated from the file size alone.

## 5. Build the size-matched baseline

Choose or train a smaller model that fits the same memory limit as the shrunk variant. Measure it on the same held-out set
in the same way. This step answers the question the first measurement cannot: whether compression beat simply choosing a
smaller model.

Accept when:

- the baseline's memory in use is within the same limit as the quantized variant;
- its scores are in the same table, with the same set hash.

## 6. Decide against the floor

A variant passes when it meets the floor from step 1 on every task type, not only on the average. Then compare it with the
size-matched baseline. Write the decision and the reason in `decision.md`. A person signs it.

Accept when:

- the decision names the variant, the floor it met or missed, and the baseline comparison;
- a named person has signed the decision with the date;
- a variant that misses the floor on any task type is recorded as rejected, with the score that failed.

## 7. Repeat when something changes

Measured quality drifts when the prompts, the decoding settings, the runtime or the device changes. Repeat steps 3 to 6
whenever one of those changes, and on a fixed schedule otherwise.

Accept when:

- `runs.log` has one line per run with the date, the set hash, the runtime version and the result;
- a run that changed a setting cannot be filed without repeating step 3.

## What each check proves and does not prove

- The score table proves how each variant did on this held-out set, with these settings. It does not prove the same
  result on other tasks, other languages or real user traffic.
- The memory figure proves the variant fits the limit on the test device. It does not prove it fits a different device,
  or a longer input than the one tested.
- The size-matched comparison proves whether compression beat a smaller model at this size. It does not prove the
  baseline is the best small model that could be made.
- The floor check proves the variant met your limit on this set. It does not prove the limit is right for your
  users. A person decides that.
- Repeat runs with the same set prove the numbers reproduce. They do not prove the held-out set is representative.
- The contamination check proves no held-out example was copied into training data by exact or normalised match. It does
  not catch paraphrases of held-out examples.

## Done means

Done means: the held-out set is frozen and hashed, every variant and the size-matched baseline have score tables built
from saved outputs, `decision.md` names the variant and the floor and is signed, and `runs.log` is set up for step 7.
A quantized file that was produced quickly but never measured is not done.

## Files to keep in the repo

    question.md     the task, the memory limit, the quality floor and the device, dated
    eval/           the held-out set, its hash, and the saved raw outputs
    scripts/        measure scripts for scores, memory and time, one per step
    results/        score tables, one row per variant and per baseline
    decision.md     the chosen variant, the floor, the baseline comparison, the signer
    runs.log        one line per run: date, set hash, runtime version, result

## Using Pauhu with this method

Pauhu is a modular AI system whose parts fit this method. It does not replace the measurements above. Where a part
supports it, an answer carries a source citation, its version date, the time it was retrieved and a receipt. Those
records help you trace where inputs came from. They do not prove the results right or the release compliant.
