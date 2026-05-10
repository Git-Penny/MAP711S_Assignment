class Session {
  static int? userId;
  static String username = "";
  static String role = "mechanic";

  static void clear() {
    userId = null;
    username = "";
    role = "mechanic";
  }
}