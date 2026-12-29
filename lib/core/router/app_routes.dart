/// Rutas de la app en un solo lugar, para no repetir strings.
abstract final class AppRoutes {
  // Sin sesión.
  static const login = '/login';
  static const loginCode = '/login/codigo';
  static const register = '/registro';
  static const registerIdentity = '/registro/identidad';
  static const registerTrade = '/registro/oficio';
  static const registerExam = '/registro/examen';
  static const registerSunat = '/registro/sunat';
  static const registerReview = '/registro/revision';

  // Sin barra inferior.
  static String request(String id) => '/solicitud/$id';
  static String job(String id) => '/trabajo/$id';
  static String jobChat(String id) => '/trabajo/$id/chat';
  static const editProfile = '/editar-perfil';
  static const documents = '/documentos';
  static const updateIdentity = '/documentos/identidad';
  static const updateCul = '/documentos/cul';
  static const payoutAccount = '/cuenta-liquidaciones';

  // Pestañas de la barra inferior.
  static const radar = '/radar';
  static const jobs = '/trabajos';
  static const earnings = '/ingresos';
  static const profile = '/perfil';
}
