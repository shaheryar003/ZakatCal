@echo off
set JAVA_HOME=C:\Program Files\Android\Android Studio\jbr
set JAVA_TOOL_OPTIONS=-Djava.nio.channels.spi.SelectorProvider=sun.nio.ch.WindowsSelectorProvider -Djava.net.preferIPv4Stack=true
set PATH=%JAVA_HOME%\bin;C:\Users\Shaheryar\flutter\bin;%PATH%

echo ==========================================
echo  JAVA_HOME : %JAVA_HOME%
echo  Gradle    : 8.6
echo  AGP       : managed by Flutter plugin
echo  Kotlin    : managed by Flutter plugin
echo ==========================================

cd /d C:\Users\Shaheryar\Desktop\Personal\ZakatCal\flutter_app
call flutter.bat clean
call flutter.bat build apk --release

if %ERRORLEVEL%==0 (
    echo.
    echo ==========================================
    echo  BUILD SUCCEEDED
    echo ==========================================
    echo APK location:
    echo   flutter_app\build\app\outputs\flutter-apk\app-release.apk
) else (
    echo.
    echo ==========================================
    echo  BUILD FAILED  (exit code %ERRORLEVEL%)
    echo ==========================================
)
