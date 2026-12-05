#!/usr/bin/env bash
# Refresh the Unicode and Markdown cases from their repos' published pages.
set -euo pipefail
cd "$(dirname "$0")/.."
curl -fsSL https://stavares843.github.io/chars-testing/skills/unicode-text-test/cases.json -o Cases/unicode.json
curl -fsSL https://stavares843.github.io/markdown-testing/skills/markdown-security-test/cases.json -o Cases/markdown.json
echo "Updated Cases/unicode.json and Cases/markdown.json"
