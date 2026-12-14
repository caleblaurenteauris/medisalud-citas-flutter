# Manual: configurar Auth Base Global en Google Apps Script

Este Apps Script conecta el formulario y los códigos con el Firebase que ya usa Flutter. En esta copia el proyecto destino es ejer9-dashboard. No se crea otra base de datos.

## 1. Revisa el manifiesto

En Apps Script, abre el engranaje (Configuración del proyecto) y confirma que esté activado «Mostrar el archivo de manifiesto appsscript.json en el editor». En tu captura ya está activado.

Vuelve al editor con el icono <> y selecciona appsscript.json. El contenido que muestras es correcto: zona horaria America/Lima, runtime V8, permisos de Forms, activadores, solicitudes externas, correo, Firestore/IAM y la configuración de aplicación web.

No hace falta cambiar esos permisos. Guarda el proyecto con Ctrl+S. Si Google solicita autorización al ejecutar funciones, revisa los permisos que solicita y autorízalos para tu propio proyecto.

## 2. Define el Firebase destino

1. En Apps Script, abre Configuración del proyecto con el engranaje.
2. Baja hasta «Propiedades del script».
3. Pulsa «Añadir propiedad del script».
4. Agrega este par:
   - Propiedad: FIREBASE_PROJECT_ID
   - Valor: ejer9-dashboard
5. Guarda las propiedades.

Al reutilizar el backend con otro Firebase, cambia el valor por el ID de ese proyecto. No uses su nombre visible si el ID es distinto.

## 3. Ejecuta la configuración inicial

1. Regresa al editor con <> y abre Código.gs.
2. Guarda con Ctrl+S.
3. En la barra superior del editor, abre el selector de funciones.
4. Selecciona configurarTodo y pulsa Ejecutar.
5. La primera vez aparecerá el consentimiento de Google. Autoriza el acceso a Forms, activadores, correo y servicios de Google necesarios para tu Firebase.
6. Espera a que el panel «Registro de ejecución» indique que terminó. Abre el detalle de la ejecución y busca las líneas «URL del formulario» y «Editar el formulario».

configurarTodo crea el formulario, instala el activador que envía el código cuando alguien responde y comprueba el acceso a Firestore y Firebase Authentication. No vuelvas a ejecutarlo sin necesidad; reutiliza el mismo formulario guardado en las propiedades del script.

## 4. Si configurarTodo informa de error de Firebase

En Google Cloud Console, asegúrate de estar mirando el proyecto cuyo ID pusiste en FIREBASE_PROJECT_ID. Deben estar disponibles Cloud Firestore API e Identity Toolkit API. La cuenta que ejecuta Apps Script debe tener acceso al proyecto Firebase y a Firestore/Authentication.

Si configurarSms muestra `IAM API has not been used ... or it is disabled` (403), abre https://console.developers.google.com/apis/api/iam.googleapis.com/overview?project=ejer9-dashboard con la cuenta que administra el proyecto, confirma arriba que el proyecto sea ejer9-dashboard y pulsa Habilitar. Espera unos minutos y ejecuta configurarSms otra vez. Habilitar IAM API también habilita IAM Service Account Credentials API. Si después aparece un error distinto sobre `iam.serviceAccounts.signJwt` o permiso denegado, conserva ese mensaje; es un problema de autorización de la cuenta y no se resuelve habilitando más APIs.

Si el error menciona permiso denegado, habilitar una API o acceso IAM, copia el texto exacto del error para diagnosticarlo. No concedas el rol Owner ni permisos amplios como solución rápida.

## 5. Configura SMS con TextBee (opcional)

Si ya tienes una API key de TextBee:

1. En Configuración del proyecto > Propiedades del script, añade:
   - Propiedad: TEXTBEE_API_KEY
   - Valor: tu clave privada de TextBee
2. Si tienes más de un dispositivo TextBee, añade también:
   - Propiedad: TEXTBEE_DEVICE_ID
   - Valor: el ID del dispositivo que aparece en TextBee
   Con un solo teléfono, esta segunda propiedad es opcional.
3. Guarda, vuelve al editor y ejecuta configurarSms.
4. Revisa «Registro de ejecución». Debe confirmar conexión con TextBee y firma de tokens de Firebase.

configurarSms prueba el SMS y la creación de un token de autenticación. La IAM API ya debe estar habilitada. Si `configurarSms` devuelve `Permission iam.serviceAccounts.signJwt denied`, concede el rol mínimo en la cuenta de servicio, no a todo el proyecto:

1. En el Registro de ejecución, copia el email que aparece después de «Cuenta de servicio de Firebase». También puede estar guardado como propiedad `FIREBASE_SA`.
2. Abre Google Cloud > IAM y administración > Cuentas de servicio y confirma que el proyecto seleccionado sea `ejer9-dashboard`.
3. Abre la cuenta `firebase-adminsdk-...` indicada por el registro, ve a **Permisos** y pulsa **Otorgar acceso**.
4. Como principal, escribe `caleblaurenteauris@gmail.com` (la cuenta que ejecuta Apps Script). Asigna **Creador de tokens de cuenta de servicio** (`roles/iam.serviceAccountTokenCreator`) y guarda.
5. Vuelve a Apps Script y ejecuta `configurarSms` de nuevo.

Este rol permite firmar JWT y crear credenciales para esa cuenta de servicio, por eso asígnalo solo a Caleb y solo sobre la cuenta Firebase indicada, no a nivel de todo el proyecto. No concedas Owner, Editor ni Service Account Admin. No compartas la API key de TextBee ni la pegues en Flutter.

## WhatsApp con GREEN-API (opcional)

El mismo Apps Script conserva la generación, el límite, el vencimiento y la validación del código. GREEN-API solo realiza el envío desde la cuenta vinculada. TextBee permanece separado y sigue enviando SMS.

1. Abre el archivo `backend/textbee/Code.gs` actualizado de este proyecto y reemplaza con su contenido el código de `Código.gs` en el Apps Script que ya está publicado. No crees otro proyecto Apps Script.
2. En `green-api.com`, crea una instancia. Copia los datos de conexión `apiUrl`, `idInstance` y `apiTokenInstance` que muestra el panel de esa instancia.
3. Desde la app WhatsApp del teléfono que será el remitente, abre **Dispositivos vinculados → Vincular dispositivo** y escanea el QR generado por GREEN-API. Verifica que la instancia quede autorizada y mantén el teléfono conectado a Internet.
4. En Apps Script, ve a **Configuración del proyecto → Propiedades del script** y agrega:
   - `GREEN_API_URL` = `apiUrl` de la instancia, por ejemplo el host HTTPS indicado por GREEN-API.
   - `GREEN_API_INSTANCE_ID` = `idInstance`.
   - `GREEN_API_TOKEN` = `apiTokenInstance`.
   Las tres son credenciales del servidor. No las pongas en Flutter, en `app_config.dart`, en Git ni en mensajes/capturas.
5. En el editor Apps Script selecciona `configurarGreenApiWhatsApp` y pulsa **Ejecutar**. La función consulta el estado de instancia, pero no envía un mensaje. Debe registrar `authorized`; si aparece `notAuthorized`, vuelve a escanear el QR.
6. Publica la versión nueva del Apps Script desde **Implementar → Administrar implementaciones → Editar → Nueva versión → Implementar**. La aplicación Flutter ya llama a la URL `/exec` configurada.
7. En el login, solicita un código a un número bajo tu control en formato internacional, por ejemplo `+51...`. La app pide el código desde una ventana; GREEN-API lo envía automáticamente al chat WhatsApp de ese número y el usuario lo escribe de regreso en la app.
8. Al validar el código, el backend busca o crea una cuenta Firebase estable por teléfono y devuelve un custom token. La aprobación del administrador queda ligada a esa cuenta, por lo que el mismo número puede volver a iniciar sesión después de cerrar la app. Si existía una solicitud WhatsApp anterior ligada a una cuenta anónima, el backend intenta conservar la decisión del administrador al migrarla por número.

El plan gratuito de GREEN-API está restringido a pocos chats. El envío automático desde una cuenta personal se hace conectando WhatsApp como dispositivo, no con WhatsApp Business Platform oficial. No uses el número principal si no quieres que un servicio externo tenga una sesión vinculada; GREEN-API recomienda que el dispositivo remitente permanezca encendido y conectado.
## 6. Publica la aplicación web

1. En el editor pulsa «Implementar» > «Nueva implementación».
2. En el selector de tipo, elige «Aplicación web».
3. Configura «Ejecutar como» con tu cuenta.
4. En «Quién tiene acceso», elige «Cualquier persona» (la opción puede decir «Cualquiera, incluso anónimo»).
5. Pulsa «Implementar» y copia la URL que termina en /exec.

La app web debe aceptar solicitudes sin que cada usuario inicie sesión en Google. El backend limita intentos y reenvíos del OTP; aun así, comparte la URL solo con tu app. Si editas código después de publicar, crea una nueva versión desde «Implementar» > «Administrar implementaciones» > editar > «Nueva versión» > «Implementar».

## 7. Copia las URL al ejecutar Flutter

Usa la URL publicada y la URL de respuesta del formulario que apareció en el registro de configurarTodo:

    cd D:\EjercicioMulti
    flutter run -d chrome --dart-define=APPS_SCRIPT_URL="URL_QUE_TERMINA_EN_EXEC" --dart-define=REGISTRATION_FORM_URL="URL_PUBLICA_DEL_FORMULARIO"

Para Android, cambia -d chrome por el ID del dispositivo que muestra flutter devices. No publiques estas URL en repositorios públicos.

## 8. Qué hace cada función

- configurarTodo: prepara el formulario y el activador, y verifica Firebase.
- actualizarFormulario: actualiza preguntas/opciones de un formulario ya creado; no crea otro.
- configurarSms: comprueba TextBee y la firma de tokens de Firebase.
- enviarCorreoDePrueba: envía correos de prueba a la cuenta que ejecuta el script.
- doPost: recibe las peticiones de la app publicada; no se ejecuta manualmente desde el editor.

Si una ejecución queda roja, abre el detalle y conserva el mensaje completo. El texto exacto permite distinguir si falta una propiedad, una API, un permiso o una clave.


