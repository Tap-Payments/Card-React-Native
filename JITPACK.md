# Android: JitPack for Tap's libraries only

Card-Android and the Tap libraries it uses are published on [JitPack](https://jitpack.io), under
the group `com.github.Tap-Payments`. React Native adds JitPack to every Android app by default and
lets it serve any `com.github.*` library. To use JitPack for Tap's libraries only, turn React
Native's JitPack off in `android/gradle.properties`:

```properties
react.includeJitpackRepository=false
```

and add it back for Tap's group alone in `android/build.gradle`:

```groovy
allprojects {
    repositories {
        exclusiveContent {
            forRepository { maven { url "https://www.jitpack.io" } }
            filter { includeGroup "com.github.Tap-Payments" }
        }
    }
}
```

If another library in your app comes from JitPack, add its group with another `includeGroup` line.
With `exclusiveContent`, Gradle also never looks for Tap's libraries in any other repository.
