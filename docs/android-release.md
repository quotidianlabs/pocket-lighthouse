# Android releases

The [Android release workflow](../.github/workflows/android-beta.yml) builds a
signed universal APK and publishes it with a SHA-256 checksum to GitHub
Releases. A beta tag creates a GitHub pre-release for direct installs.
A stable tag also submits the APK to RuStore for moderation.
Share the downloaded APK file with testers who need to install it directly.

## Cut a beta

1. Set `version: X.Y.Z+N` in [pubspec.yaml](../pubspec.yaml). Increase `N`
   for every APK distributed to testers or submitted as a new RuStore build.
2. Tag the exact commit to release. Use a tag such as `0.1.0-beta.1` whose
   version core matches the pubspec. Push that tag to trigger the workflow.
3. Download the APK and checksum from the resulting pre-release. Verify the
   download with `shasum -a 256 -c <apk-filename>.sha256`.

The workflow uses the same organization Actions secrets as Habbits and Nooka.
`ANDROID_KEYSTORE_BASE64` and `ANDROID_KEYSTORE_PASSWORD` provide the keystore.
`ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` select its signing key.
Repository secrets with these names override the organization values.
The workflow checks the selected certificate and the signed APK against the
shared certificate fingerprint before attaching the APK to the release.

For local release signing, set `storeFile`, `storePassword`, `keyAlias`,
and `keyPassword` in the ignored `android/key.properties` using the shared
keystore. Local release runs use debug signing when this file is absent.

## Set up RuStore publishing

Use the [RuStore alpha instructions](rustore-alpha.md) for the first manual
submission and its listing assets. The publication API requires an active
public version.

1. In [Pocket Lighthouse → API RuStore](https://console.rustore.ru/apps/2063793308/multi-api-key),
   create a key scoped to Pocket Lighthouse. Grant the methods for getting
   version status, creating a draft, uploading an APK, and submitting a draft
   for moderation. [RuStore key setup](https://www.rustore.ru/help/en/work-with-rustore-api/api-authorization-process)
2. Save the key as a repository Actions secret named `RUSTORE_CREDENTIALS`
   under [Pocket Lighthouse Actions secrets](https://github.com/quotidianlabs/pocket-lighthouse/settings/secrets/actions).
   Use the same JSON format as Habbits and Nooka:

   ```json
   {"key_id":"<key ID>","client_secret":"<RuStore private key>"}
   ```

The publishing script uses the [Russian Trusted Root CA](../.github/scripts/rustore-root-ca.pem)
for TLS verification on RuStore API requests. The certificate comes from
[Gosuslugi](https://gu-st.ru/content/lending/russian_trusted_root_ca_pem.crt),
as specified in [RuStore’s API domain migration guide](https://www.rustore.ru/help/en/developers/monetization/payment-callback/Preparing-the-server-for-RuStore%20API).

## Publish a stable version

1. Bump `version: X.Y.Z+N` and update
   [the Russian release notes](../android/app/rustore-release-notes-ru.txt).
   Merge the changes to `main` after CI passes.
2. Push a stable tag matching the version before the `+`. For example,
   `git tag -a 0.1.3 -m 'Pocket Lighthouse 0.1.3' origin/main` followed by
   `git push origin refs/tags/0.1.3` submits version `0.1.3`.
3. Check the workflow's RuStore link for the moderation status. RuStore uses
   the active listing details and automatically publishes the update to the
   full audience after approval.
   [RuStore publication API](https://www.rustore.ru/help/en/work-with-rustore-api/api-upload-publication-app/create-draft-version)

If a run stops at an existing draft, open it in the Console and check what
it contains. A draft from an interrupted run can be completed in the Console
with the signed APK from the GitHub release. When rerun after an accepted
submission, the workflow recognizes the same build and skips a second upload.
