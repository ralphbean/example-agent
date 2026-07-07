#!/usr/bin/env bash
# post-example.sh — Parse agent JSON output and post a comment on the GitHub issue.
#
# Required env vars:
#   GITHUB_ISSUE_URL  — HTML URL of the issue
#   GH_TOKEN          — GitHub token with issues write scope

set -euo pipefail

# Find the result JSON from the last iteration.
RESULT_FILE=""
for dir in iteration-*/output; do
  if [[ -f "${dir}/agent-result.json" ]]; then
    RESULT_FILE="${dir}/agent-result.json"
  fi
done

if [[ -z "${RESULT_FILE}" ]]; then
  echo "ERROR: agent-result.json not found in any iteration output directory" >&2
  exit 1
fi

echo "Reading result from: ${RESULT_FILE}"

if ! jq empty "${RESULT_FILE}" 2>/dev/null; then
  echo "ERROR: ${RESULT_FILE} is not valid JSON" >&2
  exit 1
fi

COMMENT=$(jq -r '.comment // empty' "${RESULT_FILE}")

if [[ -z "${COMMENT}" ]]; then
  echo "ERROR: no comment in agent result" >&2
  exit 1
fi

# Validate GITHUB_ISSUE_URL format.
if [[ ! "${GITHUB_ISSUE_URL}" =~ ^https://github\.com/[a-zA-Z0-9._-]+/[a-zA-Z0-9._-]+/issues/[0-9]+$ ]]; then
  echo "ERROR: GITHUB_ISSUE_URL does not match expected pattern: ${GITHUB_ISSUE_URL}" >&2
  exit 1
fi

REPO=$(echo "${GITHUB_ISSUE_URL}" | sed 's|https://github.com/||; s|/issues/.*||')
ISSUE_NUMBER=$(basename "${GITHUB_ISSUE_URL}")

echo "Posting comment to ${REPO}#${ISSUE_NUMBER}..."
printf '%s' "${COMMENT}" | gh issue comment "${ISSUE_NUMBER}" --repo "${REPO}" --body-file -

echo "Done."
