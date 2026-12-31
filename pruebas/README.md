# Procedimiento de pruebas

Los comandos con `sudo k3s kubectl` se ejecutan en el host como administrador. Los que usan `--kubeconfig` representan a un equipo de desarrollo y pueden ejecutarse desde otra PC con `kubectl`. En el host se antepone `k3s`, es decir, `k3s kubectl --kubeconfig=...`.

Los resultados obtenidos se registran en la sección 5 del informe y las capturas, en `evidencias/4_pruebas/`.

## P-01. Instalación

```bash
sudo k3s kubectl get nodes
sudo k3s kubectl get pods -A
```

Resultado esperado: nodo en `Ready` y pods en `Running` o `Completed`.

## P-02. Acceso

Desde otro equipo de la LAN:

```bash
curl http://IP_DEL_HOST:30080
curl http://IP_DEL_HOST:30081
```

Resultado esperado: responden las dos aplicaciones. Al repetir la segunda, el campo `Hostname` puede cambiar, porque responde un pod distinto.

## P-03. Función central

`portal` ya ocupa 2 de los 5 pods de la cuota, así que la carga de prueba solo puede llegar a 3.

```bash
K="kubectl --kubeconfig=kubeconfig-equipo-web.yaml"

$K create deployment demo --image=nginx:1.30.9-alpine --replicas=1
$K scale deployment demo --replicas=8
$K get pods
$K describe resourcequota cuota
$K get events --field-selector reason=FailedCreate

$K scale deployment demo --replicas=2
$K rollout status deployment demo
$K logs deployment/demo
$K rollout restart deployment demo
$K rollout status deployment demo
$K delete deployment demo
$K get pods
```

Resultado esperado: el namespace se mantiene en 5 pods, los eventos muestran `exceeded quota` y, al final, solo quedan los pods de `portal`.

Hay que bajar a 2 réplicas antes de reiniciar. Con la cuota llena, el reinicio no puede crear los pods nuevos y se queda esperando.

## P-04. Seguridad

```bash
kubectl --kubeconfig=kubeconfig-equipo-web.yaml get pods -n equipo-api
kubectl --kubeconfig=kubeconfig-equipo-web.yaml delete resourcequota cuota
```

Resultado esperado: `Forbidden` en ambos casos. El segundo comprueba que un equipo no puede quitarse su propia cuota.

## P-05. Recuperación / operación

```bash
sudo k3s kubectl get pods -n equipo-web
sudo k3s kubectl delete pod NOMBRE_DEL_POD -n equipo-web
sudo k3s kubectl get pods -n equipo-web
sudo reboot
```

Resultado esperado: aparece un pod nuevo y, después de reiniciar el host, P-02 vuelve a responder. Anotar cuánto tarda.

## Uso de recursos

```bash
sudo k3s kubectl top nodes
sudo k3s kubectl top pods -A
```
