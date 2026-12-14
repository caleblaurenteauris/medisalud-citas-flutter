/// Valores del despliegue actual de Auth Base Global.
/// Se pueden sustituir para otro Firebase/Apps Script con --dart-define.
const appsScriptUrl = String.fromEnvironment(
  'APPS_SCRIPT_URL',
  defaultValue: String.fromEnvironment(
    'SMS_APPS_SCRIPT_URL',
    defaultValue:
        'https://script.google.com/macros/s/AKfycbxpwiXg1xXX9jvlr0LeBD6qvAfVb72Nqt27kVz7QBc_ckZ_XJoxMPpTIq9y7NeKLuOJDA/exec',
  ),
);

const registrationFormUrl = String.fromEnvironment(
  'REGISTRATION_FORM_URL',
  defaultValue:
      'https://docs.google.com/forms/d/e/1FAIpQLSevE5y7DQRQwMQcyheHqrig87I_HM6rA6abRGaGqzLFtxFq4Q/viewform',
);
