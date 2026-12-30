# Conexión en vivo

Página estática para compartir voluntariamente la cámara o pantalla con otra persona mediante un enlace.

## Publicar gratis en GitHub Pages

1. En GitHub crea un repositorio público llamado `conexion-en-vivo`.
2. Sube `index.html` a la raíz del repositorio.
3. Abre **Settings → Pages**.
4. En **Build and deployment**, selecciona **Deploy from a branch**.
5. Elige la rama `main` y la carpeta `/ (root)`, y guarda.
6. Espera a que GitHub Pages publique la página. El enlace suele tener el formato `https://TU-USUARIO.github.io/conexion-en-vivo/`.

## Uso

- La persona que comparte abre la página y pulsa **Activar cámara** o **Compartir pantalla**.
- Acepta el permiso del navegador y copia el enlace que aparece.
- Envía ese enlace a la persona que va a mirar.
- La persona que mira abre el enlace y pulsa **Conectar**.

## Notas

- La cámara/pantalla solo se comparte tras una acción explícita y el permiso del navegador.
- Comparte el enlace únicamente con personas de confianza.
- Requiere HTTPS, conexión a internet y un navegador moderno.
- Usa PeerJS Cloud como servidor público de señalización; el vídeo se transmite mediante WebRTC. La disponibilidad del servicio público no está garantizada.
- Esta versión es una demostración inicial; no incluye contraseña, lista de acceso ni grabación.
