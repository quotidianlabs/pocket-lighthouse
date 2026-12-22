#!/usr/bin/env bash
set -euo pipefail

fail() {
  printf 'RuStore: %s\n' "$1" >&2
  exit 1
}

request() {
  local operation=$1 response
  shift
  response=$(curl --fail --silent --show-error --connect-timeout 15 --max-time 300 \
    --cacert .github/scripts/rustore-root-ca.pem "$@") ||
    fail "$operation failed. Check RuStore Console before retrying."
  jq -e '.code == "OK"' <<< "$response" > /dev/null ||
    fail "$operation was rejected. Check RuStore Console before retrying."
  printf '%s\n' "$response"
}

apk=$1
version_name=$2
version_code=$3
[[ -s $apk && $apk == *.apk ]] || fail 'The verified APK is missing.'
[[ $version_name =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && $version_code =~ ^[1-9][0-9]*$ ]] ||
  fail 'A stable version and a positive build number are required.'
[[ -n ${RUSTORE_CREDENTIALS:-} ]] || fail 'Set the RUSTORE_CREDENTIALS repository secret.'

notes_path=android/app/rustore-release-notes-ru.txt
draft_body=$(jq -en --rawfile notes "$notes_path" '
  ($notes | sub("\n$"; "")) as $text
  | select(($text | test("\\S")) and ($text | length <= 5000))
  | {
      whatsNew: $text,
      moderInfo: "Плановое обновление приложения. Описание изменений указано в разделе «Что нового».",
      publishType: "INSTANTLY",
      partialValue: 100
    }
') || fail 'Provide nonempty RuStore release notes of at most 5,000 characters.'

key_id=$(jq -er '.key_id | strings | select(length > 0)' <<< "$RUSTORE_CREDENTIALS") ||
  fail 'RUSTORE_CREDENTIALS must contain key_id and client_secret.'
client_secret=$(jq -er '.client_secret | strings | select(length > 0)' <<< "$RUSTORE_CREDENTIALS") ||
  fail 'RUSTORE_CREDENTIALS must contain key_id and client_secret.'
unset RUSTORE_CREDENTIALS
umask 077
temp_dir=$(mktemp -d)
trap 'rm -rf -- "$temp_dir"' EXIT

if [[ $client_secret == '-----BEGIN PRIVATE KEY-----'* ]]; then
  printf '%s\n' "$client_secret" > "$temp_dir/key.pem"
else
  {
    printf '%s\n' '-----BEGIN PRIVATE KEY-----'
    printf '%s' "$client_secret" | tr -d '[:space:]' | fold -w 64
    printf '\n%s\n' '-----END PRIVATE KEY-----'
  } > "$temp_dir/key.pem"
fi
unset client_secret

timestamp=$(date -u '+%Y-%m-%dT%H:%M:%S.000+00:00')
signature=$(
  printf '%s%s' "$key_id" "$timestamp" |
    openssl dgst -sha512 -sign "$temp_dir/key.pem" -passin pass: |
    openssl base64 -A
) || fail 'Could not sign the authorization request with the RuStore private key.'
api=https://public-api-m.rustore.ru
json_header='Content-Type: application/json'
auth_body=$(jq -n --arg key "$key_id" --arg time "$timestamp" --arg sig "$signature" \
  '{keyId: $key, timestamp: $time, signature: $sig}')
auth=$(request 'Authorization' --header "$json_header" --data-binary "$auth_body" "$api/public/auth/")
token=$(jq -er '.body.jwe | strings | select(test("^[A-Za-z0-9._-]+$"))' <<< "$auth") ||
  fail 'The authorization response did not contain a valid token.'
printf 'Public-Token: %s\n' "$token" > "$temp_dir/token-header"
unset token auth signature auth_body
auth_header="@$temp_dir/token-header"
versions_url="$api/public/v1/application/io.github.quotidianlabs.pocketlighthouse/version"

page=0
has_active=false
while :; do
  versions=$(request 'Version lookup' --header "$auth_header" \
    "$versions_url?filterTestingType=ALL&page=$page&size=100")
  jq -e '.body.content | type == "array"' <<< "$versions" > /dev/null ||
    fail 'The version lookup did not return a version list.'
  total_pages=$(jq -er '.body.totalPages | numbers | select(. >= 0 and . == floor)' <<< "$versions") ||
    fail 'The version lookup did not return a page count.'

  if jq -e --arg name "$version_name" --argjson build "$version_code" '
    any(.body.content[];
      .testingType == null and .versionName == $name and .versionCode == $build
      and .publishType == "INSTANTLY" and (.partialValue == -1 or .partialValue == 100)
      and (.versionStatus | IN("AUTO_CHECK", "MODERATION", "TAKEN_FOR_MODERATION", "ACTIVE")))
  ' <<< "$versions" > /dev/null; then
    printf 'RuStore already accepted %s (build %s) for automatic public release.\n' \
      "$version_name" "$version_code"
    exit 0
  fi

  if jq -e 'any(.body.content[]; .versionStatus == "DRAFT")' <<< "$versions" > /dev/null; then
    fail 'A draft already exists. Review it in the Console before attempting another submission.'
  fi
  if jq -e --argjson build "$version_code" '
    any(.body.content[];
      .versionStatus != "DELETED_DRAFT" and (.versionCode | numbers) >= $build)
  ' <<< "$versions" > /dev/null; then
    fail "Build $version_code must be higher than the builds already in RuStore."
  fi
  if jq -e 'any(.body.content[]; .testingType == null and .versionStatus == "ACTIVE")' \
    <<< "$versions" > /dev/null; then
    has_active=true
  fi
  page=$((page + 1))
  if ((page >= total_pages)); then
    break
  fi
done
[[ $has_active == true ]] || fail 'Publish the first version in RuStore Console.'

draft=$(request 'Draft creation' --header "$auth_header" --header "$json_header" \
  --data-binary "$draft_body" "$versions_url")
draft_id=$(jq -er '.body | numbers | select(. > 0 and . == floor)' <<< "$draft") ||
  fail 'RuStore did not return a draft ID.'
printf 'RuStore draft %s created for %s (build %s).\n' "$draft_id" "$version_name" "$version_code"
request 'APK upload' --header "$auth_header" --form "file=@$apk" \
  "$versions_url/$draft_id/apk?isMainApk=true" > /dev/null
request 'Moderation submission' --header "$auth_header" --request POST \
  "$versions_url/$draft_id/commit" > /dev/null
printf 'RuStore accepted %s (build %s) for moderation and automatic publication.\n' \
  "$version_name" "$version_code"
printf 'https://console.rustore.ru/apps/2063793308/versions/%s\n' "$draft_id"
