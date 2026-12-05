# OpusEncoder

Android wrapper for [libopusenc](https://opus-codec.org/docs/opus-tools/opusenc.html), used to create Ogg files in with Opus frames.

This is Beeper's fork of [element-hq/libopusencoder-android](https://github.com/element-hq/libopusencoder-android). It keeps the `io.element.android.opusencoder` API and builds libopus and libopusenc from the upstream sources in `opusencoder/src/main/cpp/opus/`.

## How to integrate it in your application

The library is published as `com.beeper:opusencoder` to this repository's GitHub Packages registry. The version is the libopus version plus a build number, e.g. `1.6.1-1` carries libopus 1.6.1. GitHub Packages needs credentials even for public packages, so use a token with `read:packages`:

```kotlin
maven {
    url = uri("https://maven.pkg.github.com/beeper/libopusencoder-android")
    credentials {
        username = providers.environmentVariable("GITHUB_USERNAME").get()
        password = providers.environmentVariable("GITHUB_PASSWORD").get()
    }
    content {
        includeModule("com.beeper", "opusencoder")
    }
}
```

```kotlin
implementation("com.beeper:opusencoder:$version")
```

## How to build

The project is prepared to be built by using:

```
./gradlew assembleRelease 
```

If you want to provide prebuilt libraries for libopus and libopusenc, you just need to add them to `opusencoder/src/main/cpp/opus/prebuilt_libs` under folders for each supported architecture and setting `opusencoder/build.gradle` as:

```groovy
externalNativeBuild {
    cmake {
        arguments "-DUSE_PREBUILTS=true"
    }
}
```

This is disabled by default, meaning both libopus and libopusenc will be built from source.

## Updating libopus or libopusenc

- libopus: replace `opusencoder/src/main/cpp/opus/libopus` with the contents of the release tarball from https://downloads.xiph.org/releases/opus/ (check it against `SHA256SUMS.txt` there). The tarball, not the git tag, has the generated `package_version` and the DNN model data the build needs.
- libopusenc: replace `opusencoder/src/main/cpp/opus/libopusenc` with `git archive` of the upstream tag from https://github.com/xiph/libopusenc, without its dotfiles, and keep our `CMakeLists.txt`. Add any new source files to it.
- Set `VERSION_NAME` to the new libopus version with build number 1 when you release.

## Releasing

Run `./release-android.sh <version>`, e.g. `./release-android.sh 1.6.1-2`, on a clean checkout of the commit to release, then run the push command it prints. The script sets `VERSION_NAME` in `gradle.properties`, commits it and creates the `android-<version>` tag. The `android release` workflow then builds the AAR with the pinned NDK, checks the 16 KB page alignment of the arm64-v8a and x86_64 libraries and the libopus version they report, creates a GitHub release with the AAR and publishes `com.beeper:opusencoder:<version>`. Published versions can't be replaced, so the workflow refuses a version that's already in the registry. Pull requests run the same build without publishing, and the AAR is attached to the run.
