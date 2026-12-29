# Build setup

Taken from Luanti's files at 81b84b8e. **Neither Windows nor Android was built here.**

## Recommended: build in GitHub Actions
Fork Luanti on GitHub and use its `windows.yml` and `android.yml` workflows. Download the results and test on your own PC and phone. Local installs needed: Git and a text editor.

## Local Windows
Windows 10/11 64-bit, Visual Studio 2022 Community ("Desktop development with C++"), CMake, Git, vcpkg.

    cmake -B build -DCMAKE_TOOLCHAIN_FILE=<vcpkg>/scripts/buildsystems/vcpkg.cmake -DCMAKE_BUILD_TYPE=Release -DRUN_IN_PLACE=1
    cmake --build build --config Release

`vcpkg.json` in the repository lists the dependencies.

## Local Android (optional)
Android Studio, JDK 17 or newer, SDK platform 36, NDK 30.0.16248370, `msgfmt` (gettext) on PATH. Gradle downloads the prebuilt native libraries.

    cd android
    ./gradlew assembleDebug

## Linux (what was run for this report)
    cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DBUILD_CLIENT=1 -DBUILD_SERVER=1 -DBUILD_UNITTESTS=1 -DBUILD_BENCHMARKS=1 -DRUN_IN_PLACE=1 -DENABLE_LTO=0
    cmake --build build
    ./bin/luantiserver --run-unittests
