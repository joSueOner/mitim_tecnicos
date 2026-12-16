// Config de API alineada con mitim-app-proveedores (rama update-2024).

enum AppMode { local, development, stage, production }

/// Cambia aquí el entorno antes de publicar.
AppMode appMode = AppMode.stage;

String get apiBaseUrl {
  switch (appMode) {
    case AppMode.local:
      return 'http://192.168.100.17:3003/api/v3/';
    case AppMode.development:
      return 'http://34.130.54.49:3002/api/v3/';
    case AppMode.stage:
      return 'http://34.130.54.49:3003/api/v3/';
    case AppMode.production:
      return 'http://34.130.54.49:3000/api/v3/';
  }
}

String get maxiaServer => 'https://aws-toolkit.maxialatam.com/mitim';

/// Tipo de usuario técnico/proveedor en el backend MITIM.
const int kTipoUsuarioTecnico = 2;
