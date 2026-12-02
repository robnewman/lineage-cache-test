# lineage-cache-test

A tiny deterministic Nextflow pipeline for testing Seqera Platform **global cache** and **data lineage** together.

- 3 samples (`--samples a,b,c`), 2 chained tasks each (`MAKE` then `UPPER`), 6 tasks total
- `UPPER` publishes one file per sample into `--outdir`, so lineage records `FileOutput` entries
- No timestamps or random values, so identical inputs give identical task hashes

## Add to Seqera Platform

1. Push this repo to GitHub.
2. In your workspace: **Launchpad > Add pipeline**, set the pipeline URL to your repo, revision `main`.
3. Pick a compute environment that has a global cache location, in a workspace with lineage enabled.
4. Set `outdir` to a bucket path the compute environment can write to (for example `s3://my-bucket/lineage-test`).

Requirements to check against current docs: global cache needs Nextflow 26.10 or later; Platform lineage needs Nextflow 25.04 or later (26.04 recommended) and AWS.

## Test sequence

Expected results are predictions, not verified behavior.

1. **Baseline** (lineage on, defaults). Note the WorkflowRun, TaskRun and FileOutput LIDs. Expect 6 tasks executed.
2. **Same inputs, new launch.** Expect 6 cached tasks, a new WorkflowRun LID, no new TaskRun records, and new FileOutput records whose `source` points at run 1. Compare session IDs.
3. **One input changed** (`--samples a,b,d`). Only the `d` tasks should execute.
4. **Lineage-off gap.** Run `--samples x,y,z` with lineage off, then again with lineage on. Check whether the cached tasks have any TaskRun record.
5. **Cache changed outside Platform.** Edit or delete one published `.upper.txt`, rerun, and compare the lineage checksum with the actual file.
6. **Same task reruns.** Delete one task's cache entry, rerun, then count the `.data.json` objects in the lineage bucket for that task hash (one means overwrite or dedup, two means append).
7. **Cross-workspace.** Run in a second workspace whose compute environment uses the same cache location, then try to open the `source` LID from there.
