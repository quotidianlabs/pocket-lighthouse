# Android beta releases

The [Android beta workflow](../.github/workflows/android-beta.yml) builds a
signed universal APK and publishes it with a SHA-256 checksum as a GitHub
pre-release. The release link requires access to the private repository.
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

## RuStore

Use the [RuStore alpha instructions](rustore-alpha.md) for the first manual
submission and its listing assets. After an active version exists, updates
can be automated using the same publication API that Habbits and Nooka use.
See the
[RuStore upload API](https://www.rustore.ru/help/en/work-with-rustore-api/api-upload-publication-app/create-draft-version).
