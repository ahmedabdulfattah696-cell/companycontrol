import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity connectivity;

  NetworkInfoImpl(this.connectivity);

  @override
  Future<bool> get isConnected async {
    // جلب حالة الاتصال (ترجع نتيجة واحدة في إصدارك)
    final ConnectivityResult result = await connectivity.checkConnectivity();

    // التحقق مما إذا كان هناك اتصال
    return result != ConnectivityResult.none;
  }
}