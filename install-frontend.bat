@echo off
echo ==========================================
echo 安装前端依赖
echo ==========================================
echo.

cd src\main\resources\static

echo 当前目录：%CD%
echo.

echo 开始安装依赖...
npm install

if %errorlevel% equ 0 (
    echo.
    echo ==========================================
    echo 依赖安装成功！
    echo ==========================================
) else (
    echo.
    echo ==========================================
    echo 依赖安装失败！
    echo ==========================================
    echo 请检查：
    echo 1. Node.js版本：node --version
    echo 2. npm版本：npm --version
    echo 3. 网络连接
)

echo.
pause
cd ..\..\..\..
