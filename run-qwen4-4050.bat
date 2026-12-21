@echo off
setlocal EnableDelayedExpansion
set "ROOT=%~dp0"

:: Use the bundled lightweight NVIDIA NVRTC (CUDA 12) DLLs
set "PATH=%ROOT%cuda;%PATH%"
set "STRATA_NVRTC=%ROOT%cuda\nvrtc64_120_0.dll"
set "EXE=%ROOT%rustingstrata.exe"

:: Tunables (override via environment variables or extra CLI args)
if "%QWEN4_ADDR%"=="" set "QWEN4_ADDR=127.0.0.1:8080"
if "%QWEN4_THREADS%"=="" set "QWEN4_THREADS=6"
if "%QWEN4_VRAM_MARGIN%"=="" set "QWEN4_VRAM_MARGIN=512"

:: Locate shard 1 of the Qwen4 GGUF model
set "MODEL=%QWEN4_MODEL%"
if "%MODEL%"=="" (
  for %%F in ("%ROOT%models\*00001-of-*.gguf") do if not defined MODEL_FOUND (
    set "MODEL=%%~fF"
    set "MODEL_FOUND=1"
  )
)
if "%MODEL%"=="" (
  for %%F in ("%ROOT%*00001-of-*.gguf") do if not defined MODEL_FOUND (
    set "MODEL=%%~fF"
    set "MODEL_FOUND=1"
  )
)
if "%MODEL%"=="" (
  for %%F in ("%ROOT%models\*.gguf") do if not defined MODEL_FOUND (
    set "MODEL=%%~fF"
    set "MODEL_FOUND=1"
  )
)

if "%MODEL%"=="" (
  echo [ERROR] No Qwen4 GGUF model found.
  echo.
  echo Put BOTH GGUF shards ^(e.g. Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf and 00002-of-00002.gguf^)
  echo inside:
  echo   %ROOT%models\
  echo.
  echo Or set QWEN4_MODEL="C:\path\to\Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf" before running.
  exit /b 1
)

if not exist "%MODEL%" (
  echo [ERROR] Model file not found: "%MODEL%"
  exit /b 1
)

set "PROFILE=%~1"
if "%PROFILE%"=="" set "PROFILE=200k"
if not "%~1"=="" shift

set "EXTRA="
:argloop
if "%~1"=="" goto :argsdone
set "EXTRA=!EXTRA! %1"
shift
goto :argloop
:argsdone

set "COMMON=--gpu --model "%MODEL%" --alias Qwen4-35B-A3B --addr %QWEN4_ADDR% --threads %QWEN4_THREADS% --cache-ram 0 --mtp 0 --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 --presence-penalty 0.0"

echo [RustingStrata] Model:   %MODEL%
echo [RustingStrata] NVRTC:   %STRATA_NVRTC%
echo [RustingStrata] Address: http://%QWEN4_ADDR%
echo.

if /i "%PROFILE%"=="daily" (
  echo [Profile: daily] CUDA, 32K ctx, q8 KV, chunk 512, vram-margin %QWEN4_VRAM_MARGIN%
  "%EXE%" serve --backend cuda %COMMON% --ctx 32768 --kv q8 --chunk 512 --vram-margin %QWEN4_VRAM_MARGIN% %EXTRA%
  goto :eof
)
if /i "%PROFILE%"=="100k" (
  echo [Profile: 100k] CUDA, 100K ctx, q4 KV, chunk 512, vram-margin %QWEN4_VRAM_MARGIN%
  "%EXE%" serve --backend cuda %COMMON% --ctx 102400 --kv q4 --chunk 512 --vram-margin %QWEN4_VRAM_MARGIN% %EXTRA%
  goto :eof
)
if /i "%PROFILE%"=="200k" (
  echo [Profile: 200k] CUDA, 200K ctx, q4 KV, chunk 512, vram-margin %QWEN4_VRAM_MARGIN%
  "%EXE%" serve --backend cuda %COMMON% --ctx 204800 --kv q4 --chunk 512 --vram-margin %QWEN4_VRAM_MARGIN% %EXTRA%
  goto :eof
)
if /i "%PROFILE%"=="262k" (
  echo [Profile: 262k] CUDA, 262K ctx, q4 KV, chunk 512, vram-margin %QWEN4_VRAM_MARGIN%
  "%EXE%" serve --backend cuda %COMMON% --ctx 262144 --kv q4 --chunk 512 --vram-margin %QWEN4_VRAM_MARGIN% %EXTRA%
  goto :eof
)
if /i "%PROFILE%"=="vulkan" (
  echo [Profile: vulkan] Vulkan fallback, 200K ctx, q4 KV, chunk 512, vram-margin %QWEN4_VRAM_MARGIN%
  "%EXE%" serve --backend vulkan %COMMON% --ctx 204800 --kv q4 --chunk 512 --vram-margin %QWEN4_VRAM_MARGIN% %EXTRA%
  goto :eof
)

echo Usage: run-qwen4-4050.bat [daily^|100k^|200k^|262k^|vulkan] [extra rustingstrata args...]
echo.
echo Environment overrides:
echo   QWEN4_MODEL        Path to shard 1 GGUF ^(auto-detected from .\models\ if unset^)
echo   QWEN4_ADDR         Listen address ^(default: 127.0.0.1:8080^)
echo   QWEN4_THREADS      CPU physical/P-core threads ^(default: 6^)
echo   QWEN4_VRAM_MARGIN  VRAM margin in MB ^(default: 512; try 768-1024 if display uses dGPU^)
exit /b 1
