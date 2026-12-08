# Directivas de Grupo (GPO) Aplicadas en Windows (gpedit.msc)

1. **Longitud minima de contrasena (14 caracteres):**
   - Ruta: Configuracion del equipo > Configuracion de Windows > Configuracion de seguridad > Directivas de cuenta > Directiva de contrasenas > Longitud minima de la contrasena = 14 caracteres.

2. **Bloqueo de almacenamiento extraible USB:**
   - Ruta: Configuracion del equipo > Plantillas administrativas > Sistema > Acceso de almacenamiento extraible > Discos extraibles: denegar acceso de lectura y escritura = Habilitada.

3. **Menor privilegio (Control de Cuentas de Usuario - UAC maximo):**
   - Ruta: Configuracion del equipo > Configuracion de Windows > Configuracion de seguridad > Directivas locales > Opciones de seguridad > Control de cuentas de usuario: comportamiento de la peticion de elevacion para administradores = Solicitar credenciales / Notificar siempre.
