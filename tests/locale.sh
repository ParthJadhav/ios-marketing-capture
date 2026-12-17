#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../templates"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
bash -n capture-marketing.sh.template
grep -Fq -- '-MarketingCaptureLocale "$L"' capture-marketing.sh.template
# Compile the Foundation-only part of the actual template on macOS.
{
    echo 'import Foundation'
    sed -n '/^enum MarketingCapture {/,/MARK: Priming vars/p' MarketingCapture.swift.template
    echo '}'
    echo 'print(MarketingCapture.localeFolder)'
} > "$tmp/main.swift"
swiftc "$tmp/main.swift" -o "$tmp/locale"
for key in en pt-BR zh-Hans zh-Hant en-GB es_419; do
    [[ "$("$tmp/locale" -MarketingCaptureLocale "$key")" == "$key" ]]
done
fallback=$("$tmp/locale")
[[ -n "$fallback" ]]
for key in '..' '../en' 'en/' '' 'en--GB'; do
    [[ "$("$tmp/locale" -MarketingCaptureLocale "$key")" == "$fallback" ]]
done
