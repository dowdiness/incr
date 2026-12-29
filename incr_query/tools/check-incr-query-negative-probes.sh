#!/usr/bin/env bash
set -euo pipefail

root="${INCR_QUERY_ROOT:-incr_query/kernel}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R "$root" "$tmp/kernel"

expected_diagnostic() {
  case "$1" in
    query_context_constructor.mbt.disabled)
      printf '%s' 'does not declare a custom constructor'
      ;;
    cutoff_eq_trait.mbt.disabled)
      printf '%s' 'Trait CutoffEq not found in package `kernel`'
      ;;
    cutoff_fields.mbt.disabled)
      printf '%s' 'has type @dowdiness/incr_query.Cutoff[Int], which is a abstract type'
      ;;
    cutoff_type_owned.mbt.disabled)
      printf '%s' 'Cutoff has no method type_owned'
      ;;
    diagnostic_fields.mbt.disabled)
      printf '%s' 'has type @dowdiness/incr_query.Diagnostic, which is a abstract type'
      ;;
    read_error_constructor.mbt.disabled)
      printf '%s' 'Cannot create values of the read-only type: CrossStore'
      ;;
    query_context_fields.mbt.disabled)
      printf '%s' 'has type @dowdiness/incr_query.QueryContext, which is a abstract type'
      ;;
    query_context_revision.mbt.disabled)
      printf '%s' 'QueryContext has no method revision'
      ;;
    query_context_revision_fake.mbt.disabled)
      printf '%s' 'The type @kernel.Revision is undefined'
      ;;
    source_set.mbt.disabled)
      printf '%s' 'Source[T] has no method set'
      ;;
    store_revision.mbt.disabled)
      printf '%s' 'Store has no method revision'
      ;;
    query_at.mbt.disabled)
      printf '%s' 'Query[K, V] has no method at'
      ;;
    transaction_debug_methods.mbt.disabled)
      printf '%s' 'Transaction has no method is_poisoned'
      ;;
    transaction_fields.mbt.disabled)
      printf '%s' 'has type @dowdiness/incr_query.Transaction, which is a abstract type'
      ;;
    view_call.mbt.disabled)
      printf '%s' 'wanted   : function type'
      ;;
    view_constructor.mbt.disabled)
      printf '%s' 'does not declare a custom constructor'
      ;;
    view_fields.mbt.disabled)
      printf '%s' 'has type @dowdiness/incr_query.View[Int], which is a abstract type'
      ;;
    arbitrary_cutoff_predicate.mbt.disabled)
      printf '%s' 'Region has no method query_with_policy'
      ;;
    public_cutoff_policy.mbt.disabled)
      printf '%s' 'Region has no method query_with_policy'
      ;;
    *)
      echo "FAIL: no expected diagnostic for $1" >&2
      return 1
      ;;
  esac
}

for probe in "$tmp/kernel"/negative/*.mbt.disabled; do
  candidate="${probe%.disabled}"
  cp "$probe" "$candidate"
  if (cd "$tmp/kernel" && moon check negative) >"$tmp/output" 2>&1; then
    echo "FAIL: negative probe unexpectedly compiled: $probe" >&2
    exit 1
  fi
  expected=$(expected_diagnostic "$(basename "$probe")")
  if ! grep -Fq "$expected" "$tmp/output"; then
    echo "FAIL: negative probe did not produce its capability diagnostic: $probe" >&2
    echo "EXPECTED: $expected" >&2
    cat "$tmp/output" >&2
    exit 1
  fi
  rm -f "$candidate"
done
echo "Incr Query negative capability probes: PASS"
