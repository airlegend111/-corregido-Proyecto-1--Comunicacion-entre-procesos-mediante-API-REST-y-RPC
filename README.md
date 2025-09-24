# Sistema P2P de Compartir Archivos

Un sistema distribuido de compartir archivos peer-to-peer con arquitectura híbrida que utiliza un servidor de directorio central y peers distribuidos. Construido con Node.js, Express y APIs REST.

## 🏗️ Arquitectura

El sistema consta de 4 microservicios principales:

1. **Servicio de Directorio** - Registro central para gestión de peers e indexación de archivos
2. **Servicio de Consulta de Archivos** - Escaneo y descubrimiento de archivos para cada peer
3. **Servicio de Transferencia** - Operaciones de subida/descarga de archivos
4. **Descubrimiento de Peers** - Bootstrap de red y monitoreo de salud

### Diagrama de Flujo de Comunicación

```mermaid
graph TB
    DS[Directory Server<br/>Puerto 9000<br/>REST + Swagger] -->|Registro| P1
    DS -->|Registro| P2
    DS -->|Registro| P3
    
    subgraph Peer 1
        P1[REST API<br/>Puerto 9001<br/>+ Swagger] -->|Primario| P2
        P1 -->|Backup| P3
        P1S[Servicio Transferencia<br/>Puerto 9002]
        P1G[gRPC Server<br/>Puerto 9002]
    end
    
    subgraph Peer 2
        P2[REST API<br/>Puerto 9003<br/>+ Swagger] -->|Primario| P3
        P2 -->|Backup| P1
        P2S[Servicio Transferencia<br/>Puerto 9004]
        P2G[gRPC Server<br/>Puerto 9004]
    end
    
    subgraph Peer 3
        P3[REST API<br/>Puerto 9005<br/>+ Swagger] -->|Primario| P1
        P3 -->|Backup| P2
        P3S[Servicio Transferencia<br/>Puerto 9006]
        P3G[gRPC Server<br/>Puerto 9006]
    end
    
    %% Conexiones de búsqueda y transferencia
    P1 -.->|Búsqueda| DS
    P2 -.->|Búsqueda| DS
    P3 -.->|Búsqueda| DS
    
    %% Health checks
    DS <-.->|Health Check| P1
    DS <-.->|Health Check| P2
    DS <-.->|Health Check| P3

    classDef server fill:#f9f,stroke:#333,stroke-width:2px
    classDef peer fill:#bbf,stroke:#333,stroke-width:2px
    classDef service fill:#dfd,stroke:#333,stroke-width:2px
    
    class DS server
    class P1,P2,P3 peer
    class P1S,P2S,P3S,P1G,P2G,P3G service
```

## 🚀 Inicio Rápido

### Prerrequisitos

- Node.js 16+ 
- npm

### Instalación

```bash
# Clonar el repositorio
git clone <repository-url>
cd p2p-file-sharing

# Instalar dependencias
npm install

# Iniciar toda la red
# En Windows (PowerShell):
.\scripts\start-network.ps1

# En Windows (CMD):
scripts\start-network.bat

# En Linux/Mac:
./scripts/start-network.sh
```

### Inicio Manual

```bash
# Iniciar servidor de directorio
node src/microservices/directory-service/index.js ./config/directory-server.json

# Iniciar servidores peer (en terminales separadas)
# Peer 1 (REST: 9001, gRPC: 9002)
node src/server/p-servidor.js ./config/peer1.json
node src/client/p-cliente.js ./config/peer1.json

# Peer 2 (REST: 9003, gRPC: 9004)
node src/server/p-servidor.js ./config/peer2.json
node src/client/p-cliente.js ./config/peer2.json

# Peer 3 (REST: 9005, gRPC: 9006)
node src/server/p-servidor.js ./config/peer3.json
node src/client/p-cliente.js ./config/peer3.json
```

## 📁 Estructura del Proyecto

```
src/
├── microservices/
│   ├── directory-service/     # Gestión central del directorio
│   │   ├── registry.service.js
│   │   ├── file-index.service.js
│   │   └── index.js
│   ├── file-query-service/    # Escaneo y descubrimiento de archivos
│   │   ├── file-scanners.js
│   │   └── index.js
│   ├── transfer-service/      # Subida/descarga de archivos
│   │   ├── upload.service.js
│   │   ├── download.service.js
│   │   └── index.js
│   └── peer-discovery/        # Bootstrap de red y salud
│       ├── bootstrap.js
│       └── health-check.js
├── client/                    # Aplicaciones cliente
│   ├── p-cliente.js
│   └── directory-client.js
├── server/                    # Servidor principal
│   └── p-servidor.js
└── utils/                     # Utilidades compartidas
    ├── config-loader.js
    ├── logger.js
    └── network.js
```
#### Flujos de Comunicación:

1. **Registro y Descubrimiento**
   - Cada peer se registra con el Directory Server (puerto 9000)
   - El Directory Server mantiene un índice actualizado de archivos
   - Los peers realizan health checks periódicos

2. **Conexiones entre Peers**
   - Cada peer tiene una conexión primaria y una de backup
   - P1 → P2 (primario), P3 (backup)
   - P2 → P3 (primario), P1 (backup)
   - P3 → P1 (primario), P2 (backup)

3. **Servicios por Peer**
   - API REST con Swagger UI
   - Servidor gRPC para comunicación entre peers
   - Servicio de Transferencia para subida/descarga de archivos

4. **Protocolos**
   - REST: Para API pública y Swagger UI
   - gRPC: Para comunicación entre peers
   - WebSocket: Para notificaciones en tiempo real
   ```

## 🔧 Configuración

### Servidor de Directorio (config/directory-server.json)
```json
{
  "serverId": "directory",
  "ip": "0.0.0.0",
  "port": 9000,
  "registryFile": "./shared-files/registry.json"
}
```

### Configuración de Peers

#### Peer 1 (config/peer1.json)
```json
{
  "peerId": "P1",
  "ip": "0.0.0.0",
  "restPort": 9001,
  "grpcPort": 9002,
  "sharedDirectory": "./shared-files/peer1",
  "friendPrimary": "http://localhost:9003",
  "friendBackup": "http://localhost:9005",
  "directoryServer": "http://localhost:9000"
}
```

#### Peer 2 (config/peer2.json)
```json
{
  "peerId": "P2",
  "ip": "0.0.0.0",
  "restPort": 9003,
  "grpcPort": 9004,
  "sharedDirectory": "./shared-files/peer2",
  "friendPrimary": "http://localhost:9005",
  "friendBackup": "http://localhost:9001",
  "directoryServer": "http://localhost:9000"
}
```

#### Peer 3 (config/peer3.json)
```json
{
  "peerId": "P3",
  "ip": "0.0.0.0",
  "restPort": 9005,
  "grpcPort": 9006,
  "sharedDirectory": "./shared-files/peer3",
  "friendPrimary": "http://localhost:9001",
  "friendBackup": "http://localhost:9003",
  "directoryServer": "http://localhost:9000"
}
```

## 🌐 Endpoints de API

### Servicio de Directorio (Puerto 9000)

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/health` | Verificación de salud |
| GET | `/ping` | Prueba de ping |
| POST | `/register` | Registrar peer |
| GET | `/peers` | Listar todos los peers |
| DELETE | `/unregister/:peerId` | Desregistrar peer |
| GET | `/search/:filename` | Buscar archivos |
| GET | `/files` | Listar todos los archivos |
| GET | `/stats` | Estadísticas del sistema |
| GET | `/api-docs` | Documentación Swagger UI |

### Servicios Peer

#### Peer 1
- REST API y Swagger UI: Puerto 9001 (`http://localhost:9001/api-docs`)
- gRPC: Puerto 9002
- Servicio de Transferencia: Puerto 9002

#### Peer 2
- REST API y Swagger UI: Puerto 9003 (`http://localhost:9003/api-docs`)
- gRPC: Puerto 9004
- Servicio de Transferencia: Puerto 9004

#### Peer 3
- REST API y Swagger UI: Puerto 9005 (`http://localhost:9005/api-docs`)
- gRPC: Puerto 9006
- Servicio de Transferencia: Puerto 9006

### Endpoints de Servicios Peer

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/health` | Verificación de salud |
| GET | `/ping` | Prueba de ping |
| GET | `/files` | Listar archivos del peer |
| POST | `/refresh` | Actualizar lista de archivos |
| GET | `/download/:filename` | Descargar archivo |
| POST | `/upload` | Subir archivo con validación y respaldo |
| GET | `/search/:filename` | Buscar archivos |
| GET | `/api-docs` | Documentación Swagger UI |

## 🎯 Ejemplos de Uso

### Usando el Cliente CLI

```bash
# Iniciar un cliente peer
node src/client/p-cliente.js config/peer1.json

# Comandos disponibles:
connect                    # Conectar a la red P2P
disconnect                 # Desconectar de la red
peers                      # Listar todos los peers
search <archivo>           # Buscar archivos
download <peerUrl> <archivo>  # Descargar archivo del peer
upload <peerUrl> <archivo>    # Subir archivo al peer
files <peerUrl>            # Obtener archivos del peer
ping <peerUrl>             # Hacer ping a un peer
status                     # Mostrar estado de conexión
```

### Usando la API HTTP

```bash
# Búsqueda en el Servidor de Directorio
curl http://localhost:9000/search/document
curl http://localhost:9000/peers

# Operaciones con Peer 1
curl http://localhost:9001/download/sample1.txt
curl -X POST -F "file=@myfile.txt" http://localhost:9001/upload
curl http://localhost:9001/files

# Operaciones con Peer 2
curl http://localhost:9003/download/sample2.txt
curl -X POST -F "file=@myfile.txt" http://localhost:9003/upload
curl http://localhost:9003/files

# Operaciones con Peer 3
curl http://localhost:9005/download/sample3.txt
curl -X POST -F "file=@myfile.txt" http://localhost:9005/upload
curl http://localhost:9005/files

# Ver documentación Swagger UI
# Directory Server: http://localhost:9000/api-docs
# Peer 1: http://localhost:9001/api-docs
# Peer 2: http://localhost:9003/api-docs
# Peer 3: http://localhost:9005/api-docs
```

## 🔍 Características

- **Arquitectura Híbrida**: Directorio central + peers distribuidos
- **Descubrimiento de Archivos**: Escaneo e indexación automática de archivos
- **Monitoreo de Salud**: Verificaciones continuas de salud de peers
- **API RESTful**: Endpoints HTTP estándar
- **Manejo de Errores**: Manejo robusto de errores y logging
- **Gestión de Configuración**: Configuración basada en JSON
- **Logging**: Logging comprensivo con timestamps
- **Validación de Archivos**: Validación de tipo y tamaño de archivos
- **Caché**: Caché de resultados de descarga
- **Respaldo**: Respaldo automático de archivos al sobrescribir

## 🛠️ Desarrollo

### Ejecutando Servicios Individuales

```bash
# Servidor de directorio (Puerto 9000)
node src/microservices/directory-service/index.js ./config/directory-server.json

# Servicios de peers
# Peer 1 (REST: 9001, gRPC: 9002)
node src/server/p-servidor.js ./config/peer1.json

# Peer 2 (REST: 9003, gRPC: 9004)
node src/server/p-servidor.js ./config/peer2.json

# Peer 3 (REST: 9005, gRPC: 9006)
node src/server/p-servidor.js ./config/peer3.json

# Servicios de transferencia (uno por peer)
node src/microservices/transfer-service/index.js ./config/peer1.json  # Puerto 9002
node src/microservices/transfer-service/index.js ./config/peer2.json  # Puerto 9004
node src/microservices/transfer-service/index.js ./config/peer3.json  # Puerto 9006
```

### Pruebas

```bash
# Probar endpoints del servicio de directorio
node src/client/directory-client.js

# Probar conectividad de peers
curl http://localhost:4000/health
curl http://localhost:3001/ping
```

## 📊 Monitoreo

- **Logs**: Escritos en el directorio `logs/`
- **Verificaciones de Salud**: Disponibles en endpoints `/health`
- **Estadísticas**: Disponibles en endpoints `/stats`
- **Estado de Peers**: Monitorear vía endpoint `/peers`

## 🔧 Solución de Problemas

### Problemas Comunes

1. **Conflictos de puertos**: Asegurar que los puertos 9000-9006 estén disponibles
2. **Directorio no encontrado**: Ejecutar `mkdir -p config/shared-files/peer{1,2,3}`
3. **Errores de permisos**: Verificar permisos de archivos en directorios compartidos
4. **Fallos de conexión**: Verificar que el servidor de directorio esté ejecutándose primero

### Modo Debug

Establecer variable de entorno para logging detallado:
```bash
DEBUG=* node src/server/p-servidor.js config/peer1.json
```

## 📝 Licencia

Licencia MIT - ver archivo LICENSE para detalles

## 🤝 Contribuir

1. Hacer fork del repositorio
2. Crear una rama de característica
3. Hacer tus cambios
4. Agregar pruebas si es aplicable
5. Enviar un pull request

## 📞 Soporte

Para problemas y preguntas, por favor abrir un issue en el repositorio.