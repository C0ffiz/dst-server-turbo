# Cómo activar las optimizaciones extra

[English](en.md) · [Português](pt.md) · **Español** · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Polski](pl.md) · [Русский](ru.md) · [한국어](ko.md) · [简体中文](zh.md) · [繁體中文](zht.md)

El mod [Optimizador del servidor](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545) ya aligera el servidor por sí solo. Las optimizaciones de esta página vienen en un programa aparte, que un mod no puede instalar.

**Solo lo instala quien aloja el servidor o el mundo.** Quien solo entra a jugar no tiene que hacer nada.

| Qué activa | Qué cambia | Windows | Linux |
| --- | --- | --- | --- |
| **Motor acelerado** | El juego calcula más rápido: muchas criaturas, mods y peleas grandes pesan menos. | sí | sí |
| **Guardar sin parones** | El mundo se guarda sin parar la partida. | no | sí |
| **Páginas grandes** | El procesador pierde menos tiempo con la memoria. | no | sí |

> Programa gratuito y de código abierto, sin relación con Klei Entertainment y **sin garantía**: lo usas bajo tu responsabilidad. Antes de empezar, haz una copia de la carpeta de tus mundos.

## Primero: mira la versión de tu juego

El número aparece en la esquina inferior de la pantalla inicial (por ejemplo, 770015). La [tabla de versiones](VERSIONS.md) dice qué archivo le sirve. Si tu número no está, el motor acelerado no se activa y el juego funciona como siempre: espera una versión nueva.

<a name="windows"></a>
## Windows

1. Cierra el juego y los servidores abiertos en este PC.
2. En la [tabla de versiones](VERSIONS.md), descarga el archivo de la columna Windows y extráelo en cualquier carpeta.
3. Haz doble clic en `install_windows.bat`. Encuentra solo la carpeta del juego. Para un servidor dedicado, arrastra la carpeta del servidor sobre ese archivo.
4. Abre el juego y entra en tu mundo. En el panel, la página **Servidor** debe mostrar **Motor acelerado: Activado**.

Para quitarlo, cierra todo y haz doble clic en `uninstall_windows.bat`.

- Windows o el antivirus puede desconfiar del archivo `dbghelp.dll`, porque no tiene firma digital. Descárgalo solo desde los enlaces de la tabla.
- Si usas otro programa que pone archivos `.dll` en la carpeta `bin64` del juego, como un desbloqueador de FPS, el motor activa solo la parte de los scripts, para que los dos no choquen. Sigue ayudando, pero menos.
- Nuestro paquete no envía nada. El paquete oficial de StarveJIT envía informes cuando el juego se cierra por un error, y pueden incluir el registro y el chat de la partida. Para no enviarlos, abre `bin64\StarveJIT\StarveJITReporter.exe` en la carpeta del juego y haz clic en **No**.

<a name="linux"></a>
## Linux

Para servidores dedicados de 64 bits, en Ubuntu 20.04, Debian 11 o sistemas más nuevos (glibc 2.29 o posterior). No necesita root y no toca la carpeta del juego.

1. En la terminal del servidor, con el mismo usuario que ejecuta el juego:

   ```sh
   curl -LO https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-linux-x64.tar.gz
   tar -xzf dst-server-turbo-linux-x64.tar.gz
   sh dst-server-turbo-linux/install.sh
   ```

2. Inicia el mundo con el comando que muestra el instalador al final. Ctrl+C guarda y cierra todo.

   ```sh
   ~/.local/share/dst-server-turbo/start.sh Cluster_1
   ```

3. Si ya tienes un script que inicia el servidor, pon `turbo` delante del comando que contiene:

   ```sh
   ~/.local/share/dst-server-turbo/turbo ./dontstarve_dedicated_server_nullrenderer_x64 -cluster Cluster_1 -shard Master
   ```

4. Entra en el juego. En el panel, la página **Servidor** debe mostrar las tres optimizaciones como **Activado**.

- Para desactivar solo una parte, cambia 1 por 0 en `~/.local/share/dst-server-turbo/turbo.conf` y reinicia el servidor.
- Para quitarlo: `sh dst-server-turbo-linux/install.sh --uninstall`. Después, vuelve a usar el comando de antes.
- Servidor alquilado: solo funciona si la empresa permite cambiar el comando que inicia el servidor. Enseña esta página a su soporte.

## Si algo sale mal

- **Sigue "Inactivo":** comprueba la versión del juego en la tabla. Después de una actualización del juego, el motor queda apagado hasta que salga una versión que la conozca. Lo demás sigue funcionando.
- **El servidor no arranca o se cierra:** quítalo y mira si se arregla. Después, [cuéntanos qué pasó](https://github.com/C0ffiz/dst-server-turbo/issues), con la versión del juego y lo que salió en la pantalla.

El motor es [StarveJIT](https://github.com/f1sherb0y/StarveJIT), de f1sherb0y, con licencia MIT.
