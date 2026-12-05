# Android releases

The [Android release workflow](../.github/workflows/android-beta.yml) builds a
signed universal APK and publishes it with a SHA-256 checksum to the private
GitHub repository. A beta tag creates a GitHub pre-release for direct installs.
A stable tag also submits the APK to RuStore for moderation.
Share the downloaded APK file with testers who need to install it directly.

## Cut a beta

1. Set `version: X.Y.Z+N` in [pubspec.yaml](../pubspec.yaml). Increase `N`
   for every APK distributed to testers or submitted as a new RuStore build.
2. Tag the exact commit to release. Use a tag such as `0.1.0-beta.1` whose
   version core matches the pubspec. Push that tag to trigger the workflow.
3. Download the APK and checksum from the resulting pre-release. Verify the
   download with `shasum -a 256 -c <apk-filename>.sha256`.

The workflow uses the repo-level `ANDROID_KEYSTORE_BASE64` and
`ANDROID_KEYSTORE_PASSWORD` secrets. Pocket Lighthouse has its own PKCS#12
keystore with alias `upload`. GitHub Free restricts private repo workflows
to repository-level secrets. The workflow verifies the APK against the
pinned public certificate fingerprint before attaching it to the release.
Keep a secure backup of the keystore and its password for future updates.

For local release signing, set `storeFile`, `storePassword`, `keyAlias`,
and `keyPassword` in the ignored `android/key.properties`. Use alias
`upload` and the same password for the PKCS#12 store and key. Local release
runs use debug signing when this file is absent.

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

## Publish a stable version

1. Bump `version: X.Y.Z+N` and update
   [the Russian release notes](../android/app/rustore-release-notes-ru.txt).
   Merge the changes to `main` after CI passes.
2. Push a stable tag matching the version before the `+`. For example,
   `git tag -a 0.1.2 -m 'Pocket Lighthouse 0.1.2' origin/main` followed by
   `git push origin refs/tags/0.1.2` submits version `0.1.2`.
3. Check the workflow's RuStore link for the moderation status. RuStore uses
   the active listing details and automatically publishes the update to the
   full audience after approval.
   [RuStore publication API](https://www.rustore.ru/help/en/work-with-rustore-api/api-upload-publication-app/create-draft-version)

If a run stops at an existing draft, open it in the Console and check what
it contains. A draft from an interrupted run can be completed in the Console
with the signed APK from the GitHub release. When rerun after an accepted
submission, the workflow recognizes the same build and skips a second upload.
