"""Canva's fork: the persistent worker for incremental compilation (`process_wrapper/worker.rs`)."""

def incremental_worker_requirements(ctx):
    """Execution requirements for a local persistent worker to run a crate's `Rustc` or `Clippy`.

    Opted into with `--define=rules_rust_incremental_worker=true`, for the crates of the main
    repository in non-`opt` builds; nothing else changes. The worker
    (`util/process_wrapper/worker.rs`) compiles with rustc's incremental compilation, under the
    execution root's `bazel-out/_rustc_worker`, when a build runs the action with the worker
    strategy (`--strategy=Rustc=worker,remote`, `--strategy=Clippy=worker,remote`).

    `supports-multiplex-workers` rather than `supports-workers`: Bazel adds a `persistentWorkerKey`
    to the remote cache key of `supports-workers` actions under
    `--experimental_remote_mark_tool_inputs`, and not of these. The command line, environment and
    inputs are untouched, so the action still hits the remote cache entries of builds without the
    define. `--modify_execution_info` cannot add the requirement: it sets an empty value, and the
    worker strategy only takes `"1"`. The worker speaks Bazel's JSON worker protocol.

    Args:
        ctx (ctx): The rule's context object.

    Returns:
        dict: The extra execution requirements, possibly empty.
    """
    if ctx.var.get("rules_rust_incremental_worker") != "true":
        return {}
    if ctx.label.workspace_name or ctx.var["COMPILATION_MODE"] == "opt":
        return {}
    return {"requires-worker-protocol": "json", "supports-multiplex-workers": "1"}
