# Plataforma local de contenedores bajo demanda (CaaS)

Proyecto 5 de Cloud Computing, Grupo 5. Escuela Politécnica Nacional, Facultad de Ingeniería en Sistemas.

La plataforma usa K3s en un solo nodo para que dos equipos de desarrollo desplieguen contenedores en espacios separados, cada uno con su propia cuenta y una cuota de recursos.

![Arquitectura](docs/diagrama_arquitectura.png)

## Componentes

| Elemento | Valor |
|---|---|
| Host | Máquina virtual `caas-lab`, Ubuntu Server 24.04 LTS |
| Kubernetes | K3s `v1.37.4+k3s1`, sin Traefik ni ServiceLB |
| `equipo-web` | Aplicación `portal` (nginx), puerto 30080 |
| `equipo-api` | Aplicación `api` (whoami), puerto 30081 |
| Cuota por equipo | 1 CPU, 1 GiB de memoria y 5 pods |
| Acceso de cada equipo | Rol `edit`, solo en su namespace |

## Estructura

| Carpeta | Contenido |
|---|---|
| `manifiestos/` | Namespaces, cuotas, cuentas y aplicaciones |
| `scripts/` | Firewall, instalación, creación de accesos y respaldo |
| `pruebas/` | Procedimiento de las pruebas P-01 a P-05 |
| `docs/` | Diagrama de arquitectura |
| `evidencias/` | Capturas y salidas de comandos por etapa |

## Instalación

Requisitos: Ubuntu Server 24.04 LTS con IP fija, acceso a Internet y un usuario con `sudo`. Los comandos se ejecutan en el host, desde la carpeta del repositorio.

1. Configurar el firewall. Reemplazar la red por la de la LAN:

   ```bash
   sudo bash scripts/01-firewall.sh 192.168.1.0/24
   ```

2. Instalar K3s:

   ```bash
   sudo bash scripts/02-instalar-k3s.sh
   ```

3. Crear los namespaces, las cuotas, las cuentas y las aplicaciones:

   ```bash
   sudo k3s kubectl apply -f manifiestos/
   ```

4. Comprobar el estado:

   ```bash
   sudo k3s kubectl get nodes
   sudo k3s kubectl get pods -A
   ```

5. Generar el acceso de cada equipo. Reemplazar la IP por la del host:

   ```bash
   sudo bash scripts/03-crear-acceso.sh equipo-web 192.168.1.50
   sudo bash scripts/03-crear-acceso.sh equipo-api 192.168.1.50
   ```

Las aplicaciones quedan disponibles en `http://IP_DEL_HOST:30080` y `http://IP_DEL_HOST:30081`.

## Seguridad

- No subir archivos kubeconfig, tokens, claves ni contraseñas. Si alguno llega al repositorio, hay que revocarlo: borrarlo no lo elimina del historial.
- Revisar las capturas antes de subirlas.
- El acceso se limita a la LAN. No se abren puertos del router hacia Internet.
