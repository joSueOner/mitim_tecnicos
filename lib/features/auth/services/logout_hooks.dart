/// Hooks opcionales registrados desde `main` tras inicializar Firebase.
/// Evita que el shell/sidebar importen Firebase (rompe widget tests).
typedef LogoutExtra = Future<void> Function();

LogoutExtra? logoutExtraHook;
