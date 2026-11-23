# Profile the Android Release build

The exported Android Studio project's `release` build type has `profileable = true`, `debuggable false`, and no packaged native debug metadata. There is no extra build variant.

Doriax may regenerate `app/build.gradle` on export. Reapply the small change with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\android\Enable-ReleaseProfiling.ps1 -AndroidStudioProject 'C:\Users\oscar\Desktop\AtaGames\flappyBird\workspaces\androidstudio'
```

In Android Studio, select **release** and use **Profile app with low overhead**. You can also build `:app:assembleRelease` and install the resulting APK on a device. For a quick RAM snapshot without the profiler, run `adb shell dumpsys meminfo com.doriax.flappybird`.
