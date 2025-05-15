# Entorno Personalizado de Kali Linux en Docker

Este proyecto configura un entorno de Kali Linux utilizando Docker y Docker Compose. La imagen de Docker resultante viene con una selección completa de herramientas de pentesting preinstaladas, ideal para pruebas de seguridad y aprendizaje.

## Contenido del Proyecto

* **`Dockerfile`**: Define los pasos para construir una imagen personalizada de Kali Linux a partir de la imagen oficial `kalilinux/kali-rolling`. Durante la construcción, actualiza los paquetes e instala varias metapackages de Kali y la herramienta `hping3`.
* **`docker-compose.yml`**: Un archivo de configuración para Docker Compose que simplifica la construcción de la imagen y la gestión del ciclo de vida del contenedor.

## Requisitos Previos

* Docker Engine instalado ([Instrucciones de Docker](https://docs.docker.com/engine/install/))
* Docker Compose V2 (generalmente incluido con Docker Desktop, o como plugin `docker compose`)

## Herramientas Preinstaladas

La imagen de Docker construida incluirá las siguientes herramientas y conjuntos de herramientas, gracias a la instalación de los siguientes metapaquetes y paquetes individuales:

1.  **`kali-linux-headless`**: Proporciona un conjunto base de herramientas de línea de comandos de Kali Linux, esenciales para operaciones sin interfaz gráfica.
2.  **`kali-tools-top10`**: Instala una colección curada de las 10 herramientas de seguridad más populares y frecuentemente utilizadas en la comunidad Kali.
3.  **`kali-linux-default`**: Contiene el conjunto estándar de herramientas que se encuentran en una instalación por defecto de Kali Linux, ofreciendo una amplia gama de utilidades para diversas tareas de pentesting.
4.  **`kali-linux-large`**: Es uno de los metapaquetes más completos, instalando una vasta selección de herramientas que cubren casi todas las categorías de pruebas de seguridad, desde el reconocimiento hasta la post-explotación.
5.  **`hping3`**: Una herramienta de línea de comandos orientada al ensamblaje y análisis de paquetes TCP/IP. Es extremadamente útil para pruebas de firewall, escaneo avanzado de puertos, pruebas de red y puede ser utilizada para simular ciertos tipos de tráfico para pruebas DoS.

## Visión General de las Herramientas Disponibles

Gracias a la instalación de los metapaquetes mencionados (especialmente `kali-linux-large`), tendrás acceso a una amplia gama de herramientas que cubren diversas fases de una prueba de penetración. Algunas de las categorías y ejemplos de herramientas notables incluyen:

* **Recopilación de Información (Information Gathering):**
    * **Nmap:** Escaneo de redes, descubrimiento de hosts, detección de puertos y servicios, identificación de sistemas operativos.
    * **dnsenum, sublist3r:** Enumeración de información DNS y subdominios.
    * **Recon-ng:** Un framework completo para el reconocimiento web.
    * **Wireshark (tshark en CLI):** Potente analizador de protocolos de red para inspeccionar el tráfico.

* **Análisis de Vulnerabilidades (Vulnerability Analysis):**
    * **Nikto:** Escáner de vulnerabilidades para servidores web.
    * **Legion:** Framework extensible y semiautomatizado para el escaneo de redes.
    * Herramientas para interactuar con bases de datos de vulnerabilidades.

* **Análisis de Aplicaciones Web (Web Application Analysis):**
    * **Burp Suite (Community Edition):** Suite integrada para pruebas de seguridad de aplicaciones web (proxy, escáner, etc.).
    * **OWASP ZAP (Zed Attack Proxy):** Escáner de seguridad de aplicaciones web de código abierto.
    * **sqlmap:** Herramienta automatizada para la detección y explotación de inyecciones SQL.
    * **gobuster, dirb:** Herramientas para descubrir contenido y directorios en servidores web.

* **Ataques de Contraseñas (Password Attacks):**
    * **John the Ripper:** Potente programa para descifrar contraseñas.
    * **Hydra:** Herramienta para realizar ataques de fuerza bruta contra servicios de login en red.
    * **Hashcat:** Herramienta avanzada para el cracking de hashes, con soporte para GPU.

* **Ataques a Redes Inalámbricas (Wireless Attacks):**
    * **Aircrack-ng suite:** Conjunto completo para auditar redes Wi-Fi (captura de paquetes, cracking de WEP/WPA/WPA2-PSK, ataques de desautenticación, etc.).

* **Herramientas de Explotación (Exploitation Tools):**
    * **Metasploit Framework:** Plataforma extensiva para desarrollar, probar y ejecutar exploits.
    * **SearchSploit:** Herramienta de línea de comandos para buscar en la base de datos de exploits Exploit-DB.

* **Sniffing y Spoofing:**
    * **Wireshark/tshark:** Captura y análisis de tráfico de red.
    * **Ettercap:** Suite para ataques Man-in-the-Middle (MitM).
    * **Responder:** Herramienta para envenenamiento de LLMNR, NBT-NS y mDNS.

* **Post-Explotación (Post Exploitation):**
    * Diversas utilidades y frameworks para mantener el acceso, escalar privilegios y moverse lateralmente en una red comprometida.

* **Análisis Forense (Forensics Tools):**
    * Aunque el análisis forense completo a menudo requiere herramientas especializadas y un entorno dedicado, `kali-linux-large` incluye utilidades que pueden ser útiles para el análisis de sistemas de archivos, recuperación de datos e investigación (ej. Autopsy (CLI), sleuthkit, foremost).

* **Ingeniería Inversa (Reverse Engineering):**
    * Herramientas como `radare2`, `GDB` (GNU Debugger).

* **Herramientas de Reporte (Reporting Tools):**
    * Utilidades para ayudar a documentar y presentar los hallazgos de una prueba de penetración.

* **hping3:**
    * Para la creación y análisis personalizado de paquetes, pruebas de firewall y simulación de tráfico de red.

Esta lista no es exhaustiva, ya que los metapaquetes instalan cientos de herramientas. La mejor forma de explorar es navegar por el menú de aplicaciones si tuvieras un entorno gráfico, o usar la línea de comandos para buscar (`apt list --installed | grep <palabra_clave>`) y aprender sobre cada una.

**Importante:**
Debido a la cantidad de metapaquetes (especialmente `kali-linux-large`), la construcción inicial de la imagen puede tardar un tiempo considerable (varios minutos, dependiendo de tu conexión a internet y hardware) y la imagen resultante ocupará un espacio significativo en disco.

## Cómo Ejecutar el Contenedor

1.  **Clona o descarga los archivos:**
    Asegúrate de tener los archivos `Dockerfile` y `docker-compose.yml` en el mismo directorio en tu máquina local.

2.  **Construir la imagen y levantar el contenedor:**
    Abre una terminal o línea de comandos, navega hasta el directorio donde guardaste los archivos y ejecuta:
    ```bash
    docker compose up -d --build
    ```
    * `docker compose up`: Este comando construye (si es necesario), crea, e inicia los servicios definidos en tu `docker-compose.yml`.
    * `-d`: Ejecuta los contenedores en modo "detached" (en segundo plano).
    * `--build`: Fuerza la reconstrucción de la imagen desde el `Dockerfile` antes de iniciar el servicio. Es útil si has realizado cambios en el `Dockerfile`.

3.  **Verificar que el contenedor está en ejecución:**
    Puedes listar los contenedores en ejecución con:
    ```bash
    docker ps
    ```
    Deberías ver un contenedor llamado `kali_custom_environment` (o el nombre que hayas configurado).

## Cómo Acceder al Contenedor (Shell Interactivo)

Una vez que el contenedor esté en funcionamiento, puedes acceder a una sesión de `bash` interactiva dentro de él para empezar a usar las herramientas. Hay dos formas principales de hacerlo:

1.  **Usando el nombre del servicio de Docker Compose:**
    Si estás en el mismo directorio que tu `docker-compose.yml`, puedes ejecutar:
    ```bash
    docker compose exec kali-custom /bin/bash
    ```
    (Donde `kali-custom` es el nombre del servicio definido en el `docker-compose.yml`).

2.  **Usando el nombre del contenedor:**
    Si conoces el nombre del contenedor (en este caso, `kali_custom_environment` según el `docker-compose.yml` proporcionado), puedes usar el comando estándar de Docker:
    ```bash
    docker exec -it kali_custom_environment /bin/bash
    ```
    * `-i`: Modo interactivo (mantiene `STDIN` abierto).
    * `-t`: Asigna un pseudo-TTY.

Una vez ejecutado cualquiera de estos comandos, estarás dentro del shell del contenedor Kali Linux y podrás empezar a utilizar las herramientas instaladas.

## Detener el Contenedor

Para detener y eliminar los contenedores, redes y volúmenes creados por `docker compose up`, puedes ejecutar desde el mismo directorio:
```bash
docker compose down
```

Si solo quieres detener los servicios sin eliminarlos:

```bash
docker compose stop
```

## Recordatorio de Uso Ético
Las herramientas incluidas en este entorno Kali Linux son poderosas y están destinadas a ser utilizadas con fines educativos y para pruebas de seguridad autorizadas. Siempre asegúrate de tener permiso explícito y por escrito antes de realizar pruebas en cualquier sistema o red que no te pertenezca. El uso no autorizado es ilegal y no ético.
