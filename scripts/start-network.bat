@echo off
chcp 65001 >nul
echo 🚀 Iniciando red P2P...

REM Verificar si Node.js está instalado
where node >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ Error: Node.js no está instalado. Por favor instala Node.js primero.
    pause
    exit /b 1
)

REM Instalar dependencias si node_modules no existe
if not exist "node_modules" (
    echo 📦 Instalando dependencias...
    npm install
)

REM Crear directorios compartidos y logs
echo 📁 Creando directorios necesarios...
if not exist "shared-files\peer1" mkdir "shared-files\peer1"
if not exist "shared-files\peer2" mkdir "shared-files\peer2"
if not exist "shared-files\peer3" mkdir "shared-files\peer3"
if not exist "logs" mkdir "logs"

REM Crear archivos de prueba si no existen
echo 📄 Verificando archivos de prueba...
if not exist "shared-files\peer1\sample1.txt" echo ¡Hola desde Peer 1! > "shared-files\peer1\sample1.txt"
if not exist "shared-files\peer2\sample2.txt" echo ¡Hola desde Peer 2! > "shared-files\peer2\sample2.txt"
if not exist "shared-files\peer3\sample3.txt" echo ¡Hola desde Peer 3! > "shared-files\peer3\sample3.txt"

REM Matar cualquier proceso node existente
echo 🔄 Limpiando procesos previos...
taskkill /F /IM node.exe >nul 2>&1
timeout /t 2 >nul

REM Configurar variables de entorno para el servidor de directorio
echo 📡 Iniciando Servidor de Directorio...
set DS_PORT=9000
set DS_SWAGGER_HOST=localhost
set DS_SWAGGER_PORT=9000
set DS_SWAGGER_SCHEME=http

start "Directory Server" /min cmd /c "set PORT=%DS_PORT% && set SWAGGER_HOST=%DS_SWAGGER_HOST% && set SWAGGER_PORT=%DS_SWAGGER_PORT% && set SWAGGER_SCHEME=%DS_SWAGGER_SCHEME% && node src/microservices/directory-service/index.js ./config/directory-server.json"
timeout /t 3 >nul

REM Configurar e iniciar Peer 1
echo 👥 Iniciando Peer 1...
set P1_CONFIG=./config/peer1.json
set P1_REST_PORT=9001
set P1_GRPC_PORT=9002
set P1_TRANSFER_PORT=9002
set P1_SWAGGER_HOST=localhost
set P1_SWAGGER_PORT=%P1_REST_PORT%
set P1_SWAGGER_SCHEME=http

start "P2P Server - Peer 1" /min cmd /c "set REST_PORT=%P1_REST_PORT% && set GRPC_PORT=%P1_GRPC_PORT% && set TRANSFER_PORT=%P1_TRANSFER_PORT% && set SWAGGER_HOST=%P1_SWAGGER_HOST% && set SWAGGER_PORT=%P1_SWAGGER_PORT% && set SWAGGER_SCHEME=%P1_SWAGGER_SCHEME% && node src/server/p-servidor.js %P1_CONFIG%"
timeout /t 2 >nul
start "P2P Client - Peer 1" /min cmd /c "set REST_PORT=%P1_REST_PORT% && set GRPC_PORT=%P1_GRPC_PORT% && node src/client/p-cliente.js %P1_CONFIG%"

REM Configurar e iniciar Peer 2
echo 👥 Iniciando Peer 2...
set P2_CONFIG=./config/peer2.json
set P2_REST_PORT=9003
set P2_GRPC_PORT=9004
set P2_TRANSFER_PORT=9004
set P2_SWAGGER_HOST=localhost
set P2_SWAGGER_PORT=%P2_REST_PORT%
set P2_SWAGGER_SCHEME=http

start "P2P Server - Peer 2" /min cmd /c "set REST_PORT=%P2_REST_PORT% && set GRPC_PORT=%P2_GRPC_PORT% && set TRANSFER_PORT=%P2_TRANSFER_PORT% && set SWAGGER_HOST=%P2_SWAGGER_HOST% && set SWAGGER_PORT=%P2_SWAGGER_PORT% && set SWAGGER_SCHEME=%P2_SWAGGER_SCHEME% && node src/server/p-servidor.js %P2_CONFIG%"
timeout /t 2 >nul
start "P2P Client - Peer 2" /min cmd /c "set REST_PORT=%P2_REST_PORT% && set GRPC_PORT=%P2_GRPC_PORT% && node src/client/p-cliente.js %P2_CONFIG%"

REM Configurar e iniciar Peer 3
echo 👥 Iniciando Peer 3...
set P3_CONFIG=./config/peer3.json
set P3_REST_PORT=9005
set P3_GRPC_PORT=9006
set P3_TRANSFER_PORT=9006
set P3_SWAGGER_HOST=localhost
set P3_SWAGGER_PORT=%P3_REST_PORT%
set P3_SWAGGER_SCHEME=http

start "P2P Server - Peer 3" /min cmd /c "set REST_PORT=%P3_REST_PORT% && set GRPC_PORT=%P3_GRPC_PORT% && set TRANSFER_PORT=%P3_TRANSFER_PORT% && set SWAGGER_HOST=%P3_SWAGGER_HOST% && set SWAGGER_PORT=%P3_SWAGGER_PORT% && set SWAGGER_SCHEME=%P3_SWAGGER_SCHEME% && node src/server/p-servidor.js %P3_CONFIG%"
timeout /t 2 >nul
start "P2P Client - Peer 3" /min cmd /c "set REST_PORT=%P3_REST_PORT% && set GRPC_PORT=%P3_GRPC_PORT% && node src/client/p-cliente.js %P3_CONFIG%"

echo.
echo ✅ ¡Red P2P iniciada exitosamente!
echo.
echo 🌐 URLs de servicios:
echo.
echo Directory Server:
echo   API REST:    http://localhost:%DS_PORT%
echo   Swagger UI:  http://localhost:%DS_PORT%/api-docs
echo.
echo Peer 1:
echo   API REST:    http://localhost:%P1_REST_PORT%
echo   Swagger UI:  http://localhost:%P1_REST_PORT%/api-docs
echo   gRPC:        localhost:%P1_GRPC_PORT%
echo   Transfer:    http://localhost:%P1_TRANSFER_PORT%
echo.
echo Peer 2:
echo   API REST:    http://localhost:%P2_REST_PORT%
echo   Swagger UI:  http://localhost:%P2_REST_PORT%/api-docs
echo   gRPC:        localhost:%P2_GRPC_PORT%
echo   Transfer:    http://localhost:%P2_TRANSFER_PORT%
echo.
echo Peer 3:
echo   API REST:    http://localhost:%P3_REST_PORT%
echo   Swagger UI:  http://localhost:%P3_REST_PORT%/api-docs
echo   gRPC:        localhost:%P3_GRPC_PORT%
echo   Transfer:    http://localhost:%P3_TRANSFER_PORT%
echo.
echo 📝 Los logs se están escribiendo en el directorio 'logs'
echo.

REM Función para verificar si un servicio está disponible
echo ⏳ Esperando a que los servicios se inicialicen completamente...

REM Verificar Directory Server
echo   🔍 Verificando Directory Server (puerto %DS_PORT%)...
:check_ds
curl -s http://localhost:%DS_PORT% >nul 2>&1
if %errorlevel% neq 0 (
    timeout /t 2 >nul
    goto check_ds
)
echo   ✅ Directory Server listo

REM Verificar Peer 1
echo   🔍 Verificando Peer 1 (puerto %P1_REST_PORT%)...
:check_p1
curl -s http://localhost:%P1_REST_PORT% >nul 2>&1
if %errorlevel% neq 0 (
    timeout /t 2 >nul
    goto check_p1
)
echo   ✅ Peer 1 listo

REM Verificar Peer 2
echo   🔍 Verificando Peer 2 (puerto %P2_REST_PORT%)...
:check_p2
curl -s http://localhost:%P2_REST_PORT% >nul 2>&1
if %errorlevel% neq 0 (
    timeout /t 2 >nul
    goto check_p2
)
echo   ✅ Peer 2 listo

REM Verificar Peer 3
echo   🔍 Verificando Peer 3 (puerto %P3_REST_PORT%)...
:check_p3
curl -s http://localhost:%P3_REST_PORT% >nul 2>&1
if %errorlevel% neq 0 (
    timeout /t 2 >nul
    goto check_p3
)
echo   ✅ Peer 3 listo

REM Todos los servicios están listos, ahora abrir Swagger UIs
echo.
echo 🌐 Todos los servicios están listos. Abriendo interfaces Swagger...
echo   📖 Abriendo Directory Server Swagger...
start "" "http://localhost:%DS_PORT%/api-docs"
timeout /t 2 >nul

echo   📖 Abriendo Peer 1 Swagger...
start "" "http://localhost:%P1_REST_PORT%/api-docs"
timeout /t 2 >nul

echo   📖 Abriendo Peer 2 Swagger...
start "" "http://localhost:%P2_REST_PORT%/api-docs"
timeout /t 2 >nul

echo   📖 Abriendo Peer 3 Swagger...
start "" "http://localhost:%P3_REST_PORT%/api-docs"
timeout /t 2 >nul

echo.
echo ✨ ¡Todas las interfaces Swagger han sido abiertas en tu navegador!
echo.
echo Presiona cualquier tecla para detener todos los servicios...
pause >nul

echo.
echo 🛑 Deteniendo todos los servicios...
taskkill /F /IM node.exe >nul 2>&1
echo ✅ Todos los servicios han sido detenidos.
timeout /t 1 >nul