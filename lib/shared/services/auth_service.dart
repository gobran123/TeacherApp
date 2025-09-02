import 'package:get/get.dart';


class AuthService extends GetxService {
String? _token;
bool get isLoggedIn => _token != null;


Future<AuthService> init() async {
// TODO: Load saved session
return this;
}


Future<void> login(String user, String pass) async {
// TODO: Implement API login
_token = 'demo-token';
}


Future<void> logout() async {
_token = null;
}
}