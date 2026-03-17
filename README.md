# 🎮 Pipeline de Datos en Tiempo Real para E-sports

## 📋 Descripción
Pipeline completo de procesamiento de datos en tiempo real para analítica de e-sports, construido en **Google Cloud Platform** con **Python**, **Apache Beam**, **Pub/Sub**, **BigQuery** y **Looker Studio**.

### 🎯 Características
- ✅ Streaming en tiempo real con latencia < 10 segundos
- ✅ Ventanas de tiempo para análisis por minuto/hora
- ✅ Particionamiento y clustering en BigQuery para optimización de costos
- ✅ Auto-escalado en Dataflow
- ✅ Dashboard interactivo en Looker Studio
- ✅ Monitoreo completo con Cloud Monitoring

## 🏗️ Arquitectura
![Arquitectura](docs/images/architecture.png)

### Componentes
1. **Simulador Python** → Genera eventos y publica en Pub/Sub
2. **Pub/Sub** → Mensajería asíncrona escalable
3. **Dataflow (Apache Beam)** → Procesamiento en streaming
4. **BigQuery** → Almacenamiento y análisis
5. **Looker Studio** → Visualización interactiva

## 🚀 Tecnologías
- **Google Cloud Platform**: Pub/Sub, Dataflow, BigQuery, Cloud Storage
- **Python**: Apache Beam, simulación de datos
- **Apache Beam**: Framework de procesamiento
- **Looker Studio**: Dashboards
- **Cloud Monitoring**: Observabilidad

## 📁 Estructura del Proyecto

streaming-sports-final-2025/
├── src/ # Código fuente
│ ├── simulator/ # Simulador de eventos
│ ├── pipeline/ # Pipeline de Dataflow
│ ├── bigquery/ # Esquemas y queries
│ └── utils/ # Utilidades
├── config/ # Configuración
├── scripts/ # Scripts de despliegue
├── notebooks/ # Análisis exploratorio
├── tests/ # Tests unitarios
└── docs/ # Documentación

text

## 🛠️ Instalación

### Prerrequisitos
- Python 3.11+
- Google Cloud SDK
- Cuenta de GCP con facturación

### 1. Clonar repositorio
```bash
git clone https://github.com/tu-usuario/streaming-sports-final-2025.git
cd streaming-sports-final-2025