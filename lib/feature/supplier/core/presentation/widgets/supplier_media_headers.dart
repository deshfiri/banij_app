import '../../../../../constants/app_constants.dart';
import '../../../../../helpers/di.dart';

/// Headers for supplier media (listing and batch photos), which the API only
/// serves to the signed-in supplier; none when there is no token.
Map<String, String> supplierMediaHeaders() {
  final token = appData.read(kKeyAccessToken)?.toString() ?? '';
  return token.isEmpty
      ? const <String, String>{}
      : <String, String>{
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        };
}
