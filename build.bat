@echo off
setlocal EnableExtensions
title Build Volume Keys Changer - GMTPC (Android Release APK)

echo [1/4] Analyzing Flutter project...
call flutter analyze
if errorlevel 1 (
    echo [ERROR] Flutter analyze failed!
    exit /b 1
)

echo [2/4] Running Flutter tests...
call flutter test
if errorlevel 1 (
    echo [ERROR] Flutter tests failed!
    exit /b 1
)

echo [3/4] Running Kotlin unit tests...
pushd android
call gradlew.bat testDebugUnitTest --no-daemon
if errorlevel 1 (
    popd
    echo [ERROR] Kotlin unit tests failed!
    exit /b 1
)
popd

echo [4/4] Building Flutter Android APK (release)...
call flutter build apk --release
if errorlevel 1 (
    echo [ERROR] Flutter APK build failed!
    exit /b 1
)

if not exist "publish" mkdir "publish"
copy /Y "build\app\outputs\flutter-apk\app-release.apk" "publish\Volume-Keys-Changer-GMTPC.apk" >nul

echo.
echo [DONE] Release APK ready at: publish\Volume-Keys-Changer-GMTPC.apk
exit /b 0
