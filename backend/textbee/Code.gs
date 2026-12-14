/**
 * REGISTRO Y RECUPERACIÓN DE CUENTAS - AuthBase (mismo método que Gestor de Flota)
 *
 * Backend gratuito de la app. Hace seis cosas:
 *   1. Crea el Google Form de registro y le instala un activador (configurarTodo).
 *   2. Cuando alguien envía el formulario, genera un código de 8 dígitos, lo guarda
 *      (cifrado con SHA-256) en Firestore -> registros_pendientes/{correo} y lo envía
 *      al correo del usuario desde tu Gmail (alEnviarFormulario).
 *   3. Verifica el código de registro que la app le envía (doPost: "verificar").
 *   4. Tras crear la cuenta en la app, marca el correo como verificado en Firebase
 *      Authentication (doPost: "confirmar_correo"); así la cuenta cumple las reglas de Firestore.
 *   5. Recuperación de contraseña: envía un código al correo de una cuenta existente
 *      (recuperaciones/{correo}), lo verifica y cambia la contraseña en Firebase
 *      Authentication (doPost: "recuperar", "verificar_recuperacion", "restablecer").
 *   6. Registro e ingreso con el CELULAR: envía un SMS real con un código de 6 dígitos desde tu
 *      propio celular Android (textbee.dev, gratis), lo verifica y entrega a la app un token
 *      personalizado de Firebase para entrar (doPost: "sms_enviar", "sms_ingresar", "sms_vincular").
 *      Así no se necesita el plan Blaze de Firebase.
 *
 * Pasos completos en firebase/INSTRUCCIONES_REGISTRO.md y firebase/INSTRUCCIONES_SMS.md
 */

const CONFIG = {
  COLECCION_REGISTROS: 'registros_pendientes',
  COLECCION_RECUPERACIONES: 'recuperaciones',
  MINUTOS_EXPIRACION: 15,
  MAX_INTENTOS: 5,
  SEGUNDOS_ENTRE_REENVIOS: 60,
  NOMBRE_APP: 'AuthBase',
  COLOR: '#FF6B35',
  COLOR_FONDO_CODIGO: '#FFF1EA',

  // --- SMS (textbee) ---
  COLECCION_SMS: 'codigos_sms',
  COLECCION_WHATSAPP: 'whatsapp_otp',
  MINUTOS_EXPIRACION_SMS: 5,
  MAX_SMS_POR_NUMERO_AL_DIA: 5, // evita que alguien llene de SMS el celular de otra persona
  MAX_SMS_AL_DIA: 45, // el plan gratis de textbee permite 50 SMS diarios
  TEXTBEE_URL: 'https://api.textbee.dev/api/v1/gateway/send-sms',
};

// Títulos de las preguntas del formulario (deben coincidir exactamente).
const PREGUNTAS = {
  NOMBRES: 'Nombres',
  APELLIDOS: 'Apellidos',
  DNI: 'DNI',
  CELULAR: 'Celular',
  CARGO: 'Puesto que solicitas',
  CORREO: 'Correo electrónico',
};
const TITULO_CARGO_ANTERIOR = 'Cargo'; // formularios creados con la versión anterior

/** ID de proyecto Firebase configurado en Propiedades del script.
 * Cambia esta propiedad al reutilizar el backend en otro ejercicio/proyecto.
 */
function firebaseProjectId_() {
  const projectId = String(PropertiesService.getScriptProperties().getProperty('FIREBASE_PROJECT_ID') || '').trim();
  if (!/^[a-z][a-z0-9-]{4,28}[a-z0-9]$/.test(projectId)) {
    throw new Error('Configura FIREBASE_PROJECT_ID con el ID del proyecto Firebase en Propiedades del script.');
  }
  return projectId;
}

// Coinciden con los roles de la app (Administrador, Recepción, Entrenador).
// Es una solicitud: el administrador confirma o cambia el rol al aprobar la cuenta.
const CARGOS = ['Recepción', 'Entrenador', 'Administrador'];
const AYUDA_CARGO = 'Tu solicitud la revisa un administrador, que confirma tu puesto y permisos al aprobar tu cuenta.';

// ---------------------------------------------------------------------------
// CONFIGURACIÓN INICIAL (ejecutar desde el editor; se puede repetir sin problema)
// ---------------------------------------------------------------------------

function configurarTodo() {
  const projectId = firebaseProjectId_();
  Logger.log('Proyecto Firebase configurado: ' + projectId);
  const props = PropertiesService.getScriptProperties();
  if (!props.getProperty('SAL')) {
    props.setProperty('SAL', Utilities.getUuid() + Utilities.getUuid());
  }

  let form;
  const formId = props.getProperty('FORM_ID');
  if (formId) {
    form = FormApp.openById(formId);
  } else {
    form = crearFormulario_();
    props.setProperty('FORM_ID', form.getId());
  }

  ScriptApp.getProjectTriggers()
    .filter((t) => t.getHandlerFunction() === 'alEnviarFormulario')
    .forEach((t) => ScriptApp.deleteTrigger(t));
  ScriptApp.newTrigger('alEnviarFormulario').forForm(form).onFormSubmit().create();

  llamarFirestore_('get', urlDoc_(CONFIG.COLECCION_REGISTROS, 'prueba-de-conexion@ejemplo.com'));
  Logger.log('Conexión con Firestore: OK');

  buscarUsuarioAuth_('prueba-de-conexion@ejemplo.com');
  Logger.log('Conexión con Firebase Authentication: OK · ' + firebaseProjectId_());

  Logger.log('URL del formulario (copiar en RegistroConfig.urlFormulario): ' + form.getPublishedUrl());
  Logger.log('Editar el formulario: ' + form.getEditUrl());
}

/**
 * Actualiza el formulario YA CREADO a la versión actual: la pregunta "Cargo" pasa a
 * "Puesto que solicitas" con las opciones Recepción / Entrenador / Administrador.
 * Ejecutar una vez desde el editor (no crea otro formulario; la URL no cambia).
 */
function actualizarFormulario() {
  const formId = PropertiesService.getScriptProperties().getProperty('FORM_ID');
  if (!formId) throw new Error('Primero ejecuta configurarTodo.');
  const form = FormApp.openById(formId);

  const item = form
    .getItems(FormApp.ItemType.LIST)
    .find((i) => [PREGUNTAS.CARGO, TITULO_CARGO_ANTERIOR].indexOf(i.getTitle().trim()) >= 0);
  if (!item) throw new Error('No se encontró la pregunta del puesto en el formulario.');

  item.asListItem().setTitle(PREGUNTAS.CARGO).setHelpText(AYUDA_CARGO).setChoiceValues(CARGOS).setRequired(true);
  Logger.log('Formulario actualizado: "' + PREGUNTAS.CARGO + '" -> ' + CARGOS.join(', '));
  Logger.log('URL del formulario (no cambia): ' + form.getPublishedUrl());
}

/** Envía un correo de prueba a tu propia cuenta para ver cómo llega el código. */
function enviarCorreoDePrueba() {
  const miCorreo = Session.getEffectiveUser().getEmail();
  enviarCorreo_(miCorreo, 'Prueba', '12345678', 'registro');
  enviarCorreo_(miCorreo, 'Prueba', '87654321', 'recuperacion');
  Logger.log('Correos de prueba enviados a ' + miCorreo);
}

function crearFormulario_() {
  const form = FormApp.create('Registro - ' + CONFIG.NOMBRE_APP);
  form.setDescription(
    'Completa tus datos para crear tu cuenta del personal en ' + CONFIG.NOMBRE_APP + '. ' +
    'Al enviar el formulario recibirás un código de verificación de 8 dígitos en tu correo.'
  );
  form.setConfirmationMessage(
    '¡Listo! Enviamos un código de verificación de 8 dígitos a tu correo. ' +
    'Vuelve a la app e ingrésalo para activar tu cuenta.'
  );
  form.setCollectEmail(false);
  form.setAllowResponseEdits(false);
  form.setShowLinkToRespondAgain(false);

  const soloLetras = FormApp.createTextValidation()
    .requireTextMatchesPattern('^[A-Za-zÁÉÍÓÚáéíóúÑñÜü ]{2,60}$')
    .setHelpText('Solo letras (2 a 60 caracteres).')
    .build();

  form.addTextItem().setTitle(PREGUNTAS.NOMBRES).setRequired(true).setValidation(soloLetras);
  form.addTextItem().setTitle(PREGUNTAS.APELLIDOS).setRequired(true).setValidation(soloLetras);

  form.addTextItem()
    .setTitle(PREGUNTAS.DNI)
    .setRequired(true)
    .setValidation(
      FormApp.createTextValidation()
        .requireTextMatchesPattern('^\\d{8}$')
        .setHelpText('El DNI debe tener 8 dígitos.')
        .build()
    );

  form.addTextItem()
    .setTitle(PREGUNTAS.CELULAR)
    .setRequired(true)
    .setValidation(
      FormApp.createTextValidation()
        .requireTextMatchesPattern('^9\\d{8}$')
        .setHelpText('Ingresa un celular de 9 dígitos que empiece con 9.')
        .build()
    );

  form.addListItem().setTitle(PREGUNTAS.CARGO).setHelpText(AYUDA_CARGO).setChoiceValues(CARGOS).setRequired(true);

  form.addTextItem()
    .setTitle(PREGUNTAS.CORREO)
    .setHelpText('De preferencia Gmail. Aquí llegará tu código de verificación.')
    .setRequired(true)
    .setValidation(
      FormApp.createTextValidation().requireTextIsEmail().setHelpText('Ingresa un correo válido.').build()
    );

  return form;
}

// ---------------------------------------------------------------------------
// ACTIVADOR: se ejecuta cada vez que alguien envía el formulario
// ---------------------------------------------------------------------------

function alEnviarFormulario(e) {
  const datos = leerRespuestas_(e.response);
  const email = normalizarCorreo_(datos.correo);
  if (!esCorreoValido_(email)) {
    console.warn('Registro ignorado, correo inválido: ' + datos.correo);
    return;
  }

  const codigo = generarCodigo_();
  const ahora = new Date();
  llamarFirestore_('patch', urlDoc_(CONFIG.COLECCION_REGISTROS, email), {
    fields: aCamposFirestore_({
      nombres: datos.nombres,
      apellidos: datos.apellidos,
      dni: datos.dni,
      celular: datos.celular,
      cargo: datos.cargo,
      email: email,
      estado: 'PENDIENTE',
      codigoHash: hash_(email, codigo),
      intentos: 0,
      creado: ahora,
      ultimoEnvio: ahora,
      expira: sumarMinutos_(ahora, CONFIG.MINUTOS_EXPIRACION),
    }),
  });

  enviarCorreo_(email, datos.nombres, codigo, 'registro');
}

function leerRespuestas_(respuesta) {
  const porTitulo = {};
  respuesta.getItemResponses().forEach((ir) => {
    porTitulo[ir.getItem().getTitle().trim()] = String(ir.getResponse() || '').trim();
  });
  return {
    nombres: porTitulo[PREGUNTAS.NOMBRES] || '',
    apellidos: porTitulo[PREGUNTAS.APELLIDOS] || '',
    dni: porTitulo[PREGUNTAS.DNI] || '',
    celular: porTitulo[PREGUNTAS.CELULAR] || '',
    cargo: porTitulo[PREGUNTAS.CARGO] || porTitulo[TITULO_CARGO_ANTERIOR] || '',
    correo: porTitulo[PREGUNTAS.CORREO] || '',
  };
}

// ---------------------------------------------------------------------------
// APLICACIÓN WEB: la app llama aquí
// ---------------------------------------------------------------------------

function doPost(e) {
  let respuesta;
  try {
    const cuerpo = JSON.parse((e && e.postData && e.postData.contents) || '{}');
    const email = normalizarCorreo_(cuerpo.email);
    const codigo = String(cuerpo.codigo || '');
    const accion = String(cuerpo.accion || '');

    if (accion === 'whatsapp_enviar' || accion === 'whatsapp_verificar') {
      respuesta = atenderWhatsApp_(accion, cuerpo);
    } else if (accion.indexOf('sms_') === 0) {
      respuesta = atenderSms_(accion, cuerpo);
    } else if (!esCorreoValido_(email)) {
      respuesta = { ok: false, error: 'CORREO_INVALIDO' };
    } else if (cuerpo.accion === 'verificar') {
      respuesta = verificarCodigoRegistro_(email, codigo);
    } else if (cuerpo.accion === 'reenviar') {
      respuesta = reenviarCodigoRegistro_(email);
    } else if (cuerpo.accion === 'confirmar_correo') {
      respuesta = confirmarCorreo_(email, codigo);
    } else if (cuerpo.accion === 'recuperar') {
      respuesta = solicitarRecuperacion_(email);
    } else if (cuerpo.accion === 'verificar_recuperacion') {
      respuesta = verificarRecuperacion_(email, codigo);
    } else if (cuerpo.accion === 'restablecer') {
      respuesta = restablecerContrasena_(email, codigo, String(cuerpo.password || ''));
    } else {
      respuesta = { ok: false, error: 'ACCION_INVALIDA' };
    }
  } catch (err) {
    console.error(err);
    respuesta = { ok: false, error: 'ERROR_SERVIDOR' };
  }
  return ContentService.createTextOutput(JSON.stringify(respuesta)).setMimeType(ContentService.MimeType.JSON);
}

// --- OTP de WhatsApp con GREEN-API (usa Firestore existente; no requiere Cloud Functions) ---

function atenderWhatsApp_(accion, cuerpo) {
  if (accion === 'whatsapp_enviar') return enviarCodigoWhatsApp_(cuerpo);
  if (accion === 'whatsapp_verificar') return verificarCodigoWhatsApp_(cuerpo);
  return { ok: false, error: 'ACCION_INVALIDA' };
}

function usuarioAnonimoWhatsApp_(idToken) {
  if (!idToken) return null;
  const user = usuarioDeIdToken_(idToken);
  if (!user || user.disabled || user.email || user.phoneNumber) return null;
  const providers = (user.providerUserInfo || []).map((p) => p.providerId).filter(Boolean);
  if (providers.some((provider) => provider !== 'anonymous')) return null;
  return user;
}

function normalizarTelefonoE164_(valor) {
  const phone = String(valor || '').replace(/[\s().-]/g, '');
  return /^\+[1-9]\d{7,14}$/.test(phone) ? phone : null;
}

function configuracionGreenApiWhatsApp_() {
  const props = PropertiesService.getScriptProperties();
  const apiUrl = String(props.getProperty('GREEN_API_URL') || '').trim().replace(/\/+$/, '');
  const instanceId = String(props.getProperty('GREEN_API_INSTANCE_ID') || '').trim();
  const token = String(props.getProperty('GREEN_API_TOKEN') || '').trim();
  if (!apiUrl || !instanceId || !token) {
    throw new Error('Configura GREEN_API_URL, GREEN_API_INSTANCE_ID y GREEN_API_TOKEN en Propiedades del script.');
  }
  // Solo permite hosts oficiales de GREEN-API, nunca una URL arbitraria.
  const host = apiUrl.match(/^https:\/\/([^/:?#]+)(?::443)?$/i);
  if (!host || !/^(?:[a-z0-9-]+\.)?api\.green-?api\.com$/i.test(host[1])) {
    throw new Error('GREEN_API_URL debe ser el host HTTPS apiUrl que muestra tu instancia GREEN-API.');
  }
  if (!/^\d{6,20}$/.test(instanceId) || !/^[A-Za-z0-9_-]{8,256}$/.test(token)) {
    throw new Error('GREEN_API_INSTANCE_ID o GREEN_API_TOKEN no tienen un formato válido.');
  }
  return { apiUrl: apiUrl, instanceId: instanceId, token: token };
}

/** Comprueba configuración y estado de la instancia, sin enviar mensajes. */
function configurarGreenApiWhatsApp() {
  const config = configuracionGreenApiWhatsApp_();
  let response;
  try {
    response = UrlFetchApp.fetch(
      config.apiUrl + '/waInstance' + encodeURIComponent(config.instanceId) +
        '/getStateInstance/' + encodeURIComponent(config.token),
      { method: 'get', muteHttpExceptions: true }
    );
  } catch (_) {
    throw new Error('No se pudo conectar con GREEN-API. Revisa la URL y la conexión del servicio.');
  }
  if (response.getResponseCode() !== 200) {
    throw new Error('GREEN-API rechazó la consulta de estado (HTTP ' + response.getResponseCode() + '). Revisa la URL, el ID y el token de la instancia.');
  }
  const result = JSON.parse(response.getContentText() || '{}');
  Logger.log('Estado de GREEN-API: ' + String(result.stateInstance || 'desconocido'));
  if (result.stateInstance !== 'authorized') {
    Logger.log('La instancia aún no está autorizada. Vincula el WhatsApp con el QR de GREEN-API y vuelve a ejecutar esta función.');
  } else {
    Logger.log('GREEN-API está lista. No se envió ningún mensaje de prueba.');
  }
}

function enviarCodigoWhatsApp_(cuerpo) {
  const user = usuarioAnonimoWhatsApp_(String(cuerpo.idToken || ''));
  if (!user) return { ok: false, error: 'SESION_TEMPORAL_INVALIDA' };
  const phone = normalizarTelefonoE164_(cuerpo.telefono);
  if (!phone) return { ok: false, error: 'TELEFONO_INVALIDO' };

  let greenApi;
  try {
    greenApi = configuracionGreenApiWhatsApp_();
  } catch (error) {
    console.error(String(error));
    return { ok: false, error: 'WHATSAPP_NO_CONFIGURADO' };
  }

  const now = Date.now();
  const docId = hash_(phone, 'whatsapp');
  const code = generarCodigo_(6);
  const name = String(cuerpo.nombre || 'Usuario').trim().slice(0, 80) || 'Usuario';
  const reservation = conCandado_(() => {
    const previous = leerDoc_(CONFIG.COLECCION_WHATSAPP, docId);
    const lastSentAt = previous && previous.ultimoEnvio instanceof Date ? previous.ultimoEnvio.getTime() : 0;
    if (now - lastSentAt < 60000) {
      return { ok: false, error: 'WHATSAPP_ESPERA', segundos: Math.ceil((60000 - (now - lastSentAt)) / 1000) };
    }
    const windowStart = previous && previous.inicioVentana instanceof Date ? previous.inicioVentana.getTime() : 0;
    const sendCount = now - windowStart < 24 * 60 * 60 * 1000 ? Number(previous && previous.enviosHoy || 0) : 0;
    if (sendCount >= 5) return { ok: false, error: 'WHATSAPP_LIMITE_DIARIO' };

    const start = sendCount === 0 ? new Date(now) : new Date(windowStart);
    llamarFirestore_('patch', urlDoc_(CONFIG.COLECCION_WHATSAPP, docId), {
      fields: aCamposFirestore_({
        uid: user.localId,
        phone: phone,
        name: name,
        codigoHash: hash_(user.localId + '|' + phone, code),
        intentos: 0,
        estado: 'PENDIENTE',
        creado: new Date(now),
        ultimoEnvio: new Date(now),
        expira: sumarMinutos_(new Date(now), 5),
        inicioVentana: start,
        enviosHoy: sendCount + 1,
      }),
    });
    return { ok: true };
  });
  if (!reservation.ok) return reservation;

  const body = {
    chatId: phone.replace(/^\+/, '') + '@c.us',
    message: 'Tu código de verificación de Auth Base es: ' + code + '. Vence en 5 minutos. No lo compartas.',
  };
  let response;
  try {
    response = UrlFetchApp.fetch(
      greenApi.apiUrl + '/waInstance' + encodeURIComponent(greenApi.instanceId) +
        '/sendMessage/' + encodeURIComponent(greenApi.token),
      {
        method: 'post',
        contentType: 'application/json',
        payload: JSON.stringify(body),
        muteHttpExceptions: true,
      }
    );
  } catch (_) {
    actualizarDoc_(CONFIG.COLECCION_WHATSAPP, docId, { estado: 'ERROR', codigoHash: '' });
    console.error('No se pudo conectar con GREEN-API al enviar el código.');
    return { ok: false, error: 'WHATSAPP_NO_ENVIADO' };
  }
  let sendResult = {};
  try {
    sendResult = JSON.parse(response.getContentText() || '{}');
  } catch (_) {
    sendResult = {};
  }
  if (response.getResponseCode() < 200 || response.getResponseCode() >= 300 || !sendResult.idMessage) {
    console.error('GREEN-API rechazó WhatsApp. HTTP ' + response.getResponseCode());
    actualizarDoc_(CONFIG.COLECCION_WHATSAPP, docId, { estado: 'ERROR', codigoHash: '' });
    return { ok: false, error: 'WHATSAPP_NO_ENVIADO' };
  }
  return { ok: true };
}

function verificarCodigoWhatsApp_(cuerpo) {
  const user = usuarioAnonimoWhatsApp_(String(cuerpo.idToken || ''));
  if (!user) return { ok: false, error: 'SESION_TEMPORAL_INVALIDA' };
  const phone = normalizarTelefonoE164_(cuerpo.telefono);
  if (!phone) return { ok: false, error: 'TELEFONO_INVALIDO' };
  const code = String(cuerpo.codigo || '').trim();
  if (!/^\d{6}$/.test(code)) return { ok: false, error: 'CODIGO_FORMATO' };

  return conCandado_(() => {
    const docId = hash_(phone, 'whatsapp');
    const challenge = leerDoc_(CONFIG.COLECCION_WHATSAPP, docId);
    if (!challenge || challenge.estado !== 'PENDIENTE' || challenge.uid !== user.localId || challenge.phone !== phone) {
      return { ok: false, error: 'SIN_CODIGO' };
    }
    if (!(challenge.expira instanceof Date) || challenge.expira.getTime() < Date.now()) {
      actualizarDoc_(CONFIG.COLECCION_WHATSAPP, docId, { estado: 'EXPIRADO', codigoHash: '' });
      return { ok: false, error: 'CODIGO_EXPIRADO' };
    }
    if (Number(challenge.intentos || 0) >= CONFIG.MAX_INTENTOS) {
      actualizarDoc_(CONFIG.COLECCION_WHATSAPP, docId, { estado: 'BLOQUEADO', codigoHash: '' });
      return { ok: false, error: 'DEMASIADOS_INTENTOS' };
    }
    if (hash_(user.localId + '|' + phone, code) !== challenge.codigoHash) {
      actualizarDoc_(CONFIG.COLECCION_WHATSAPP, docId, { intentos: Number(challenge.intentos || 0) + 1 });
      return { ok: false, error: 'CODIGO_INCORRECTO' };
    }

    // La cuenta anónima solo protege el envío/verificación del OTP. El inicio
    // de sesión real usa una cuenta estable por teléfono, igual que el flujo SMS.
    let account = buscarUsuarioPorTelefono_(phone);
    if (!account) account = crearUsuarioConTelefono_(phone);
    if (account.disabled) {
      actualizarDoc_(CONFIG.COLECCION_WHATSAPP, docId, { estado: 'USADO', codigoHash: '' });
      return { ok: false, error: 'CUENTA_DESHABILITADA' };
    }
    if (!account.displayName && challenge.name) {
      llamarAuth_('update', { localId: account.localId, displayName: challenge.name });
    }

    const status = registrarSolicitudAccesoWhatsApp_(account.localId, phone, challenge.name || 'Usuario WhatsApp');
    if (status === 'denied') {
      actualizarDoc_(CONFIG.COLECCION_WHATSAPP, docId, { estado: 'USADO', codigoHash: '' });
      return { ok: false, error: 'ACCESO_DENEGADO' };
    }

    const token = crearTokenPersonalizado_(account.localId);
    actualizarDoc_(CONFIG.COLECCION_WHATSAPP, docId, { estado: 'USADO', codigoHash: '' });
    return { ok: true, token: token };
  });
}

/** Guarda la aprobación bajo la cuenta estable del teléfono. Si ya existía
 * una solicitud anónima de WhatsApp para ese número, conserva su decisión. */
function registrarSolicitudAccesoWhatsApp_(uid, phone, name) {
  const current = leerDoc_('access_requests', uid);
  if (current && (current.status === 'approved' || current.status === 'denied')) {
    return current.status;
  }

  let previous = null;
  if (!current || current.status === 'pending') {
    previous = buscarSolicitudWhatsAppPorTelefono_(phone);
  }
  const status = previous && (previous.status === 'approved' || previous.status === 'denied')
    ? previous.status
    : current && current.status
      ? current.status
      : previous && previous.status
        ? previous.status
        : 'pending';
  const fields = {
    name: current && current.name || previous && previous.name || name,
    email: current && current.email || previous && previous.email || '',
    phone: phone,
    provider: 'whatsapp',
    status: status,
  };
  fields.requestedAt = current && current.requestedAt || previous && previous.requestedAt || new Date();
  const review = previous || current;
  if (review && review.reviewedBy) fields.reviewedBy = review.reviewedBy;
  if (review && review.reviewedAt) fields.reviewedAt = review.reviewedAt;
  llamarFirestore_('patch', urlDoc_('access_requests', uid), {
    fields: aCamposFirestore_(fields),
  });
  return status;
}

/** Recupera aprobaciones antiguas que quedaron ligadas al UID anónimo temporal. */
function buscarSolicitudWhatsAppPorTelefono_(phone) {
  const url = 'https://firestore.googleapis.com/v1/projects/' + firebaseProjectId_() +
    '/databases/(default)/documents:runQuery';
  const results = llamarFirestore_('post', url, {
    structuredQuery: {
      from: [{ collectionId: 'access_requests' }],
      where: {
        fieldFilter: {
          field: { fieldPath: 'phone' },
          op: 'EQUAL',
          value: { stringValue: phone },
        },
      },
      limit: 25,
    },
  }) || [];
  const matches = results
    .filter((result) => result.document && result.document.fields)
    .map((result) => ({
      uid: String(result.document.name || '').split('/').pop(),
      data: deCamposFirestore_(result.document.fields),
    }))
    .filter((row) => row.data.provider === 'whatsapp' && row.data.phone === phone);
  const approved = matches.find((row) => row.data.status === 'approved');
  if (approved) return approved.data;
  const denied = matches.find((row) => row.data.status === 'denied');
  if (denied) return denied.data;
  return matches[0] ? matches[0].data : null;
}

// --- Registro ---

function verificarCodigoRegistro_(email, codigo) {
  return conCandado_(() => {
    const r = comprobarCodigo_(CONFIG.COLECCION_REGISTROS, email, codigo, 'SIN_REGISTRO');
    if (!r.ok) return r;

    if (r.doc.estado !== 'VERIFICADO') {
      actualizarDoc_(CONFIG.COLECCION_REGISTROS, email, { estado: 'VERIFICADO', verificado: new Date() });
    }
    return {
      ok: true,
      datos: {
        nombres: r.doc.nombres,
        apellidos: r.doc.apellidos,
        dni: r.doc.dni,
        celular: r.doc.celular,
        cargo: r.doc.cargo,
      },
    };
  });
}

function reenviarCodigoRegistro_(email) {
  const doc = leerDoc_(CONFIG.COLECCION_REGISTROS, email);
  if (!doc || doc.estado === 'USADO') return { ok: false, error: 'SIN_REGISTRO' };

  const espera = segundosDeEspera_(doc);
  if (espera > 0) return { ok: false, error: 'ESPERA', segundos: espera };

  const codigo = generarCodigo_();
  actualizarDoc_(CONFIG.COLECCION_REGISTROS, email, nuevoCodigo_(email, codigo));
  enviarCorreo_(email, doc.nombres, codigo, 'registro');
  return { ok: true };
}

/**
 * Después de que la app creó la cuenta con el correo ya verificado por el código:
 * marca emailVerified = true en Firebase Authentication y deja el registro como USADO.
 */
function confirmarCorreo_(email, codigo) {
  return conCandado_(() => {
    const r = comprobarCodigo_(CONFIG.COLECCION_REGISTROS, email, codigo, 'SIN_REGISTRO');
    if (!r.ok) return r;
    if (r.doc.estado !== 'VERIFICADO') return { ok: false, error: 'SIN_REGISTRO' };

    const usuario = buscarUsuarioAuth_(email);
    if (!usuario) return { ok: false, error: 'SIN_CUENTA' };

    llamarAuth_('update', { localId: usuario.localId, emailVerified: true });
    actualizarDoc_(CONFIG.COLECCION_REGISTROS, email, { estado: 'USADO', usado: new Date() });
    return { ok: true };
  });
}

// --- Recuperación de contraseña ---

function solicitarRecuperacion_(email) {
  const previo = leerDoc_(CONFIG.COLECCION_RECUPERACIONES, email);
  if (previo && previo.estado !== 'USADO') {
    const espera = segundosDeEspera_(previo);
    if (espera > 0) return { ok: false, error: 'ESPERA', segundos: espera };
  }

  // No se revela si el correo tiene cuenta: se responde igual, pero solo se envía si existe.
  const usuario = buscarUsuarioAuth_(email);
  if (!usuario) return { ok: true };

  const codigo = generarCodigo_();
  llamarFirestore_('patch', urlDoc_(CONFIG.COLECCION_RECUPERACIONES, email), {
    fields: aCamposFirestore_(
      Object.assign({ email: email, uid: usuario.localId, creado: new Date() }, nuevoCodigo_(email, codigo))
    ),
  });
  enviarCorreo_(email, usuario.displayName || '', codigo, 'recuperacion');
  return { ok: true };
}

function verificarRecuperacion_(email, codigo) {
  return conCandado_(() => {
    const r = comprobarCodigo_(CONFIG.COLECCION_RECUPERACIONES, email, codigo, 'SIN_SOLICITUD');
    return r.ok ? { ok: true } : r;
  });
}

function restablecerContrasena_(email, codigo, password) {
  if (!esContrasenaValida_(password)) return { ok: false, error: 'CONTRASENA_INVALIDA' };

  return conCandado_(() => {
    const r = comprobarCodigo_(CONFIG.COLECCION_RECUPERACIONES, email, codigo, 'SIN_SOLICITUD');
    if (!r.ok) return r;

    cambiarContrasenaAuth_(r.doc.uid, password);
    // El código queda inutilizado: para otro cambio hay que pedir un código nuevo.
    actualizarDoc_(CONFIG.COLECCION_RECUPERACIONES, email, { estado: 'USADO', usado: new Date() });
    return { ok: true };
  });
}

// ---------------------------------------------------------------------------
// SMS CON TU CELULAR ANDROID (textbee) + INGRESO CON TOKEN PERSONALIZADO DE FIREBASE
// ---------------------------------------------------------------------------

// (Opcional) Tu celular para probar con enviarSmsDePrueba(), por ejemplo '987654321'.
const NUMERO_PARA_PRUEBA = '';

/**
 * Ejecutar UNA vez desde el editor, después de guardar TEXTBEE_API_KEY en
 * Configuración del proyecto > Propiedades del script. Comprueba textbee, busca la cuenta
 * de servicio de Firebase y prueba que se puedan firmar los tokens de ingreso.
 */
function configurarSms() {
  Logger.log('Proyecto Firebase configurado: ' + firebaseProjectId_());
  const props = PropertiesService.getScriptProperties();
  if (!props.getProperty('SAL')) props.setProperty('SAL', Utilities.getUuid() + Utilities.getUuid());

  const apiKey = props.getProperty('TEXTBEE_API_KEY');
  if (!apiKey) {
    throw new Error('Falta la propiedad TEXTBEE_API_KEY (Configuración del proyecto > Propiedades del script).');
  }
  const r = UrlFetchApp.fetch('https://api.textbee.dev/api/v1/gateway/devices', {
    headers: { 'x-api-key': apiKey },
    muteHttpExceptions: true,
  });
  if (r.getResponseCode() >= 300) throw new Error('textbee respondió ' + r.getResponseCode() + ': ' + r.getContentText());
  const dispositivos = JSON.parse(r.getContentText()).data || [];
  if (!dispositivos.length) {
    throw new Error('No hay celulares en textbee: instala la app de textbee en tu Android e inicia sesión con tu cuenta.');
  }
  dispositivos.forEach((d) =>
    Logger.log('Celular en textbee: ' + d.brand + ' ' + d.model + ' (id ' + d._id + ') · activo: ' + d.enabled +
      ' · última señal: ' + d.lastHeartbeat)
  );
  Logger.log('Conexión con textbee: OK');

  Logger.log('Cuenta de servicio de Firebase: ' + cuentaDeServicio_());
  crearTokenPersonalizado_('prueba-de-configuracion');
  Logger.log('Firma de tokens de ingreso: OK');
  Logger.log('Todo listo. Publica una NUEVA VERSIÓN de la implementación para que la app lo use.');
}

/** Envía un SMS de prueba a NUMERO_PARA_PRUEBA (no cuenta como código de ingreso). */
function enviarSmsDePrueba() {
  const telefono = normalizarTelefono_(NUMERO_PARA_PRUEBA);
  if (!telefono) throw new Error('Escribe tu celular en NUMERO_PARA_PRUEBA (9 dígitos, empieza con 9).');
  const ok = enviarSms_(telefono, CONFIG.NOMBRE_APP + ': tu codigo es 123456. Vence en 5 min.');
  Logger.log(ok ? 'SMS enviado a ' + telefono + '. Revisa tu celular.' : 'textbee no pudo enviar el SMS (ver registros).');
}

function atenderSms_(accion, cuerpo) {
  const telefono = normalizarTelefono_(cuerpo.telefono);
  if (!telefono) return { ok: false, error: 'TELEFONO_INVALIDO' };
  const codigo = String(cuerpo.codigo || '');

  if (accion === 'sms_enviar') return enviarCodigoSms_(telefono);
  if (accion === 'sms_ingresar') return ingresarConSms_(telefono, codigo);
  if (accion === 'sms_vincular') return vincularSms_(telefono, codigo, String(cuerpo.idToken || ''));
  return { ok: false, error: 'ACCION_INVALIDA' };
}

/** Genera un código de 6 dígitos y lo envía por SMS, con límites contra el abuso. */
function enviarCodigoSms_(telefono) {
  if (!PropertiesService.getScriptProperties().getProperty('TEXTBEE_API_KEY')) {
    return { ok: false, error: 'SMS_NO_CONFIGURADO' };
  }
  return conCandado_(() => {
    const hoy = Utilities.formatDate(new Date(), 'America/Lima', 'yyyy-MM-dd');
    const previo = leerDoc_(CONFIG.COLECCION_SMS, telefono);
    let enviosHoy = 0;
    if (previo) {
      const espera = segundosDeEspera_(previo);
      if (espera > 0) return { ok: false, error: 'ESPERA', segundos: espera };
      enviosHoy = previo.dia === hoy ? previo.enviosHoy || 0 : 0;
      if (enviosHoy >= CONFIG.MAX_SMS_POR_NUMERO_AL_DIA) return { ok: false, error: 'LIMITE_NUMERO' };
    }
    if (!reservarCupoDiario_(hoy)) return { ok: false, error: 'LIMITE_DIARIO' };

    const codigo = generarCodigo_(6);
    // Corto y SIN tildes: así viaja en UN solo SMS (con tildes el límite baja de 160 a 70
    // caracteres y el celular tendría que partirlo, lo que suele fallar o ser filtrado).
    const mensaje = CONFIG.NOMBRE_APP + ': tu codigo es ' + codigo + '. Vence en ' + CONFIG.MINUTOS_EXPIRACION_SMS + ' min.';
    if (!enviarSms_(telefono, mensaje)) return { ok: false, error: 'SMS_NO_ENVIADO' };

    const ahora = new Date();
    llamarFirestore_('patch', urlDoc_(CONFIG.COLECCION_SMS, telefono), {
      fields: aCamposFirestore_({
        telefono: telefono,
        codigoHash: hash_(telefono, codigo),
        intentos: 0,
        estado: 'PENDIENTE',
        ultimoEnvio: ahora,
        expira: sumarMinutos_(ahora, CONFIG.MINUTOS_EXPIRACION_SMS),
        dia: hoy,
        enviosHoy: enviosHoy + 1,
      }),
    });
    return { ok: true, segundos: CONFIG.SEGUNDOS_ENTRE_REENVIOS };
  });
}

/**
 * Código correcto: entra a la cuenta que tiene ese celular o, la primera vez, la crea.
 * Devuelve un token personalizado con el que la app inicia sesión en Firebase.
 */
function ingresarConSms_(telefono, codigo) {
  return conCandado_(() => {
    const r = comprobarCodigo_(CONFIG.COLECCION_SMS, telefono, codigo, 'SIN_CODIGO', 6);
    if (!r.ok) return r;

    let usuario = buscarUsuarioPorTelefono_(telefono);
    const nuevo = !usuario;
    if (nuevo) usuario = crearUsuarioConTelefono_(telefono);
    if (usuario.disabled) return { ok: false, error: 'CUENTA_DESHABILITADA' };

    const token = crearTokenPersonalizado_(usuario.localId); // si falla, el código sigue sirviendo
    registrarSolicitudAccesoSms_(usuario.localId, telefono);
    actualizarDoc_(CONFIG.COLECCION_SMS, telefono, { estado: 'USADO', usado: new Date() });
    return { ok: true, token: token, nuevo: nuevo };
  });
}

/** Los usuarios que llegan por SMS también esperan autorización del administrador principal. */
function registrarSolicitudAccesoSms_(uid, telefono) {
  const existente = llamarFirestore_('get', urlDoc_('access_requests', uid));
  const estado = existente && existente.fields && existente.fields.status
    ? existente.fields.status.stringValue
    : '';
  if (estado === 'approved' || estado === 'denied') return;
  llamarFirestore_('patch', urlDoc_('access_requests', uid), {
    fields: aCamposFirestore_({
      name: 'Usuario SMS',
      email: '',
      phone: telefono,
      provider: 'phone',
      status: 'pending',
      requestedAt: new Date(),
    }),
  });
}

/** Agrega el celular verificado a la cuenta que ya inició sesión (Ajustes > Métodos de acceso). */
function vincularSms_(telefono, codigo, idToken) {
  if (!idToken) return { ok: false, error: 'SIN_SESION' };
  return conCandado_(() => {
    const r = comprobarCodigo_(CONFIG.COLECCION_SMS, telefono, codigo, 'SIN_CODIGO', 6);
    if (!r.ok) return r;

    const yo = usuarioDeIdToken_(idToken);
    if (!yo) return { ok: false, error: 'SIN_SESION' };
    const dueno = buscarUsuarioPorTelefono_(telefono);
    if (dueno && dueno.localId !== yo.localId) return { ok: false, error: 'TELEFONO_EN_USO' };

    llamarAuth_('update', { localId: yo.localId, phoneNumber: telefono });
    actualizarDoc_(CONFIG.COLECCION_SMS, telefono, { estado: 'USADO', usado: new Date() });
    return { ok: true };
  });
}

function enviarSms_(telefono, mensaje) {
  const props = PropertiesService.getScriptProperties();
  const cuerpo = { recipients: [telefono], message: mensaje };
  const dispositivo = props.getProperty('TEXTBEE_DEVICE_ID'); // opcional: si tienes varios celulares
  if (dispositivo) cuerpo.deviceId = dispositivo;

  const r = UrlFetchApp.fetch(CONFIG.TEXTBEE_URL, {
    method: 'post',
    contentType: 'application/json',
    headers: { 'x-api-key': props.getProperty('TEXTBEE_API_KEY') },
    payload: JSON.stringify(cuerpo),
    muteHttpExceptions: true,
  });
  if (r.getResponseCode() >= 300) {
    console.error('textbee respondió ' + r.getResponseCode() + ': ' + r.getContentText());
    return false;
  }
  const datos = JSON.parse(r.getContentText() || '{}').data || {};
  return datos.success !== false;
}

/** Cupo global de SMS del día (el plan gratis de textbee tiene 50 diarios). */
function reservarCupoDiario_(hoy) {
  const props = PropertiesService.getScriptProperties();
  const cupo = JSON.parse(props.getProperty('SMS_CUPO') || '{}');
  const usados = cupo.dia === hoy ? cupo.usados || 0 : 0;
  if (usados >= CONFIG.MAX_SMS_AL_DIA) return false;
  props.setProperty('SMS_CUPO', JSON.stringify({ dia: hoy, usados: usados + 1 }));
  return true;
}

// Celular peruano en formato internacional: +519XXXXXXXX
function normalizarTelefono_(valor) {
  let d = String(valor || '').replace(/\D/g, '');
  if (d.length === 11 && d.indexOf('51') === 0) d = d.substring(2);
  return /^9\d{8}$/.test(d) ? '+51' + d : null;
}

function buscarUsuarioPorTelefono_(telefono) {
  const r = llamarAuth_('lookup', { phoneNumber: [telefono] });
  return (r.users && r.users[0]) || null;
}

function crearUsuarioConTelefono_(telefono) {
  const r = UrlFetchApp.fetch('https://identitytoolkit.googleapis.com/v1/projects/' + firebaseProjectId_() + '/accounts', {
    method: 'post',
    contentType: 'application/json',
    headers: cabecerasGoogle_(),
    payload: JSON.stringify({ phoneNumber: telefono }),
    muteHttpExceptions: true,
  });
  if (r.getResponseCode() >= 300) {
    throw new Error('No se pudo crear la cuenta (' + r.getResponseCode() + '): ' + r.getContentText());
  }
  return { localId: JSON.parse(r.getContentText()).localId, disabled: false };
}

/** Valida el ID token de la sesión de la app y devuelve su cuenta (o null si no es válido). */
function usuarioDeIdToken_(idToken) {
  try {
    const r = llamarAuth_('lookup', { idToken: idToken });
    return (r.users && r.users[0]) || null;
  } catch (err) {
    console.warn('ID token inválido: ' + err);
    return null;
  }
}

/** Cuenta de servicio "firebase-adminsdk-…" del proyecto (se busca una vez y se recuerda). */
function cuentaDeServicio_() {
  const props = PropertiesService.getScriptProperties();
  const guardada = props.getProperty('FIREBASE_SA');
  if (guardada) return guardada;

  const r = UrlFetchApp.fetch('https://iam.googleapis.com/v1/projects/' + firebaseProjectId_() + '/serviceAccounts?pageSize=100', {
    headers: cabecerasGoogle_(),
    muteHttpExceptions: true,
  });
  if (r.getResponseCode() >= 300) {
    throw new Error('No se pudo leer las cuentas de servicio (' + r.getResponseCode() + '). Habilita la "Identity and ' +
      'Access Management (IAM) API" en Google Cloud (ver INSTRUCCIONES_SMS.md). ' + r.getContentText());
  }
  const cuenta = (JSON.parse(r.getContentText()).accounts || []).find((a) => a.email.indexOf('firebase-adminsdk') === 0);
  if (!cuenta) throw new Error('No se encontró la cuenta de servicio firebase-adminsdk del proyecto.');
  props.setProperty('FIREBASE_SA', cuenta.email);
  return cuenta.email;
}

/**
 * Token personalizado de Firebase (JWT) firmado por Google con la cuenta de servicio, sin
 * guardar ninguna clave privada: se usa la API IAM Service Account Credentials (signJwt).
 */
function crearTokenPersonalizado_(uid) {
  const cuenta = cuentaDeServicio_();
  const ahora = Math.floor(Date.now() / 1000);
  const datos = {
    iss: cuenta,
    sub: cuenta,
    aud: 'https://identitytoolkit.googleapis.com/google.identity.identitytoolkit.v1.IdentityToolkit',
    iat: ahora,
    exp: ahora + 3600,
    uid: uid,
  };
  const r = UrlFetchApp.fetch(
    'https://iamcredentials.googleapis.com/v1/projects/-/serviceAccounts/' + encodeURIComponent(cuenta) + ':signJwt',
    {
      method: 'post',
      contentType: 'application/json',
      headers: cabecerasGoogle_(),
      payload: JSON.stringify({ payload: JSON.stringify(datos) }),
      muteHttpExceptions: true,
    }
  );
  if (r.getResponseCode() >= 300) {
    throw new Error('No se pudo firmar el token (' + r.getResponseCode() + '). Revisa en INSTRUCCIONES_SMS.md el rol ' +
      '"Creador de tokens de cuenta de servicio" y la "IAM Service Account Credentials API". ' + r.getContentText());
  }
  return JSON.parse(r.getContentText()).signedJwt;
}

// --- Lógica común de códigos ---

/** Valida el código contra el documento guardado. Devuelve { ok, doc } o { ok: false, error }. */
function comprobarCodigo_(coleccion, email, codigo, errorSinDoc, longitud) {
  if (!new RegExp('^\\d{' + (longitud || 8) + '}$').test(codigo)) return { ok: false, error: 'CODIGO_FORMATO' };

  const doc = leerDoc_(coleccion, email);
  if (!doc || doc.estado === 'USADO') return { ok: false, error: errorSinDoc };
  if (doc.expira < new Date()) return { ok: false, error: 'CODIGO_EXPIRADO' };
  if (doc.intentos >= CONFIG.MAX_INTENTOS) return { ok: false, error: 'DEMASIADOS_INTENTOS' };

  if (hash_(email, codigo) !== doc.codigoHash) {
    actualizarDoc_(coleccion, email, { intentos: doc.intentos + 1 });
    return { ok: false, error: 'CODIGO_INCORRECTO', intentosRestantes: CONFIG.MAX_INTENTOS - doc.intentos - 1 };
  }
  return { ok: true, doc: doc };
}

function nuevoCodigo_(email, codigo) {
  const ahora = new Date();
  return {
    codigoHash: hash_(email, codigo),
    intentos: 0,
    estado: 'PENDIENTE',
    ultimoEnvio: ahora,
    expira: sumarMinutos_(ahora, CONFIG.MINUTOS_EXPIRACION),
  };
}

function segundosDeEspera_(doc) {
  const esperaMs = CONFIG.SEGUNDOS_ENTRE_REENVIOS * 1000 - (Date.now() - doc.ultimoEnvio.getTime());
  return esperaMs > 0 ? Math.ceil(esperaMs / 1000) : 0;
}

// El candado evita que se prueben códigos en paralelo para saltarse el límite de intentos.
function conCandado_(fn) {
  const lock = LockService.getScriptLock();
  lock.waitLock(15000);
  try {
    return fn();
  } finally {
    lock.releaseLock();
  }
}

// ---------------------------------------------------------------------------
// CORREO
// ---------------------------------------------------------------------------

function enviarCorreo_(email, nombres, codigo, tipo) {
  const esRecuperacion = tipo === 'recuperacion';
  const asunto = esRecuperacion ? 'código de recuperación' : 'código de verificación';
  const subtitulo = esRecuperacion ? 'Recuperación de contraseña' : 'Verificación de correo electrónico';
  const instruccion = esRecuperacion
    ? 'Usa este código para restablecer tu contraseña:'
    : 'Usa este código para activar tu cuenta:';
  const aviso = esRecuperacion
    ? 'Si no solicitaste recuperar tu contraseña, ignora este mensaje: tu cuenta sigue segura.'
    : 'Si no solicitaste este registro, ignora este mensaje.';
  const nombre = escaparHtml_(nombres || '');

  const htmlBody =
    '<div style="font-family:Arial,Helvetica,sans-serif;background:#F7F8FA;padding:32px 12px">' +
    '<div style="max-width:480px;margin:0 auto;background:#FFFFFF;border-radius:20px;padding:32px;border:1px solid #E2E8F0">' +
    '<h2 style="margin:0 0 4px;color:' + CONFIG.COLOR + '">' + CONFIG.NOMBRE_APP + '</h2>' +
    '<p style="margin:0 0 24px;color:#64748B;font-size:14px">' + subtitulo + '</p>' +
    '<p style="color:#0F172A;font-size:15px">Hola' + (nombre ? ' ' + nombre : '') + ',</p>' +
    '<p style="color:#334155;font-size:15px">' + instruccion + '</p>' +
    '<div style="background:' + CONFIG.COLOR_FONDO_CODIGO + ';border-radius:14px;padding:18px;text-align:center;margin:20px 0">' +
    '<span style="font-size:34px;font-weight:bold;letter-spacing:8px;color:' + CONFIG.COLOR + '">' + codigo + '</span>' +
    '</div>' +
    '<p style="color:#64748B;font-size:13px">El código vence en ' + CONFIG.MINUTOS_EXPIRACION + ' minutos. ' + aviso + '</p>' +
    '</div></div>';

  MailApp.sendEmail({
    to: email,
    subject: codigo + ' es tu ' + asunto + ' - ' + CONFIG.NOMBRE_APP,
    name: CONFIG.NOMBRE_APP,
    htmlBody: htmlBody,
    body:
      'Hola' + (nombres ? ' ' + nombres : '') + ', tu ' + asunto + ' de ' + CONFIG.NOMBRE_APP + ' es: ' + codigo +
      '. Vence en ' + CONFIG.MINUTOS_EXPIRACION + ' minutos. ' + aviso,
  });
}

// ---------------------------------------------------------------------------
// FIREBASE (APIs REST con la cuenta de Google dueña del script)
// ---------------------------------------------------------------------------

function cabecerasGoogle_() {
  return {
    Authorization: 'Bearer ' + ScriptApp.getOAuthToken(),
    'x-goog-user-project': firebaseProjectId_(),
  };
}

function urlDoc_(coleccion, email) {
  return (
    'https://firestore.googleapis.com/v1/projects/' + firebaseProjectId_() +
    '/databases/(default)/documents/' + coleccion + '/' + encodeURIComponent(email)
  );
}

function llamarFirestore_(metodo, url, cuerpo) {
  const opciones = {
    method: metodo,
    contentType: 'application/json',
    headers: cabecerasGoogle_(),
    muteHttpExceptions: true,
  };
  if (cuerpo) opciones.payload = JSON.stringify(cuerpo);

  const r = UrlFetchApp.fetch(url, opciones);
  const estado = r.getResponseCode();
  if (estado === 404) return null;
  if (estado >= 300) throw new Error('Firestore respondió ' + estado + ': ' + r.getContentText());
  return JSON.parse(r.getContentText() || '{}');
}

function leerDoc_(coleccion, email) {
  const doc = llamarFirestore_('get', urlDoc_(coleccion, email));
  return doc ? deCamposFirestore_(doc.fields) : null;
}

function actualizarDoc_(coleccion, email, parcial) {
  const mascara = Object.keys(parcial)
    .map((k) => 'updateMask.fieldPaths=' + encodeURIComponent(k))
    .join('&');
  llamarFirestore_('patch', urlDoc_(coleccion, email) + '?' + mascara + '&currentDocument.exists=true', {
    fields: aCamposFirestore_(parcial),
  });
}

// Firebase Authentication (API de administración de Identity Toolkit).
function llamarAuth_(accion, cuerpo) {
  const r = UrlFetchApp.fetch(
    'https://identitytoolkit.googleapis.com/v1/projects/' + firebaseProjectId_() + '/accounts:' + accion,
    {
      method: 'post',
      contentType: 'application/json',
      headers: cabecerasGoogle_(),
      payload: JSON.stringify(cuerpo),
      muteHttpExceptions: true,
    }
  );
  if (r.getResponseCode() >= 300) {
    throw new Error('Firebase Authentication respondió ' + r.getResponseCode() + ': ' + r.getContentText());
  }
  return JSON.parse(r.getContentText() || '{}');
}

function buscarUsuarioAuth_(email) {
  const r = llamarAuth_('lookup', { email: [email] });
  return (r.users && r.users[0]) || null;
}

function cambiarContrasenaAuth_(uid, password) {
  llamarAuth_('update', { localId: uid, password: password });
}

function aCamposFirestore_(obj) {
  const campos = {};
  Object.keys(obj).forEach((k) => {
    const v = obj[k];
    if (v instanceof Date) campos[k] = { timestampValue: v.toISOString() };
    else if (typeof v === 'boolean') campos[k] = { booleanValue: v };
    else if (typeof v === 'number') campos[k] = Number.isInteger(v) ? { integerValue: String(v) } : { doubleValue: v };
    else if (v === null || v === undefined) campos[k] = { nullValue: null };
    else campos[k] = { stringValue: String(v) };
  });
  return campos;
}

function deCamposFirestore_(campos) {
  const obj = {};
  Object.keys(campos || {}).forEach((k) => {
    const v = campos[k];
    if ('stringValue' in v) obj[k] = v.stringValue;
    else if ('integerValue' in v) obj[k] = Number(v.integerValue);
    else if ('doubleValue' in v) obj[k] = v.doubleValue;
    else if ('booleanValue' in v) obj[k] = v.booleanValue;
    else if ('timestampValue' in v) obj[k] = new Date(v.timestampValue);
    else obj[k] = null;
  });
  return obj;
}

// ---------------------------------------------------------------------------
// UTILIDADES
// ---------------------------------------------------------------------------

function generarCodigo_(longitud) {
  const n = longitud || 8;
  let codigo = '';
  while (codigo.length < n) {
    const hex = Utilities.getUuid().replace(/-/g, '');
    for (const c of hex) {
      const d = parseInt(c, 16);
      if (d < 10 && codigo.length < n) codigo += d;
    }
  }
  return codigo;
}

function hash_(email, codigo) {
  const sal = PropertiesService.getScriptProperties().getProperty('SAL');
  const bytes = Utilities.computeDigest(
    Utilities.DigestAlgorithm.SHA_256,
    sal + '|' + email + '|' + codigo,
    Utilities.Charset.UTF_8
  );
  return bytes.map((b) => ('0' + (b & 0xff).toString(16)).slice(-2)).join('');
}

// Misma regla que la app: mínimo 8 caracteres, con letras y números.
function esContrasenaValida_(password) {
  return password.length >= 8 && password.length <= 64 && /[A-Za-z]/.test(password) && /\d/.test(password);
}

function normalizarCorreo_(correo) {
  return String(correo || '').trim().toLowerCase();
}

function esCorreoValido_(correo) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(correo);
}

function sumarMinutos_(fecha, minutos) {
  return new Date(fecha.getTime() + minutos * 60 * 1000);
}

function escaparHtml_(texto) {
  return String(texto)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}



