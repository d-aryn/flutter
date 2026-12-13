import 'package:http/http.dart' as http;

/// main.dart asks for a client here, so `package:http` stays inside
/// core/api and the repositories (tool/check_layers.sh).
http.Client createHttpClient() => http.Client();
