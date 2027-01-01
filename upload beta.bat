@echo off
setlocal EnableExtensions
title Upload Beta Flutter (Edge S3 Speed Trace)

set "APK_PATH=publish\Volume-Keys-Changer-GMTPC.apk"
if not exist "%APK_PATH%" (
    echo [INFO] %APK_PATH% not found, running build.bat first...
    call build.bat
    if errorlevel 1 exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\upload_beta_s3.ps1" -FilePath "%APK_PATH%" -Owner "ghostminhtoan" -Repo "volume.keys.changer-GMTPC" -Tag "beta-flutter" -ReleaseName "beta flutter" -AssetName "Volume-Keys-Changer-GMTPC.apk"
exit /b %ERRORLEVEL%
