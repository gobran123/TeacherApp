import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'dart:async';

class ConnectivityService extends GetxService {
  final Connectivity _connectivity = Connectivity();
  final InternetConnectionChecker _internetChecker = InternetConnectionChecker();
  
  final RxBool _isConnected = false.obs;
  final RxBool _hasInternet = false.obs;
  final Rx<ConnectivityResult> _connectionType = ConnectivityResult.none.obs;
  
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  StreamSubscription<InternetConnectionStatus>? _internetSubscription;
  
  // Getters
  bool get isConnected => _isConnected.value;
  bool get hasInternet => _hasInternet.value;
  ConnectivityResult get connectionType => _connectionType.value;
  String get connectionStatus => _getConnectionStatus();
  
  @override
  Future<void> onInit() async {
    super.onInit();
    await _initConnectivity();
    _startListening();
  }
  
  @override
  void onClose() {
    _connectivitySubscription?.cancel();
    _internetSubscription?.cancel();
    super.onClose();
  }
  
  Future<void> _initConnectivity() async {
    try {
      // التحقق من الاتصال الأولي
      ConnectivityResult result = await _connectivity.checkConnectivity();
      _connectionType.value = result;
      _isConnected.value = result != ConnectivityResult.none;
      
      // التحقق من الإنترنت
      if (_isConnected.value) {
        bool hasInternet = await _internetChecker.hasConnection;
        _hasInternet.value = hasInternet;
      } else {
        _hasInternet.value = false;
      }
    } catch (e) {
      print('خطأ في تهيئة الاتصال: $e');
      _isConnected.value = false;
      _hasInternet.value = false;
    }
  }
  
  void _startListening() {
    // الاستماع لتغييرات الاتصال
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (ConnectivityResult result) async {
        _connectionType.value = result;
        _isConnected.value = result != ConnectivityResult.none;
        
        if (_isConnected.value) {
          // التحقق من جودة الإنترنت
          bool hasInternet = await _internetChecker.hasConnection;
          _hasInternet.value = hasInternet;
          
          if (hasInternet) {
            _onConnectionRestored();
          }
        } else {
          _hasInternet.value = false;
          _onConnectionLost();
        }
      },
    );
    
    // الاستماع لحالة الإنترنت
    _internetSubscription = _internetChecker.onStatusChange.listen(
      (InternetConnectionStatus status) {
        bool hasInternet = status == InternetConnectionStatus.connected;
        _hasInternet.value = hasInternet;
        
        if (hasInternet && _isConnected.value) {
          _onConnectionRestored();
        } else {
          _onConnectionLost();
        }
      },
    );
  }
  
  String _getConnectionStatus() {
    if (!_isConnected.value) {
      return 'غير متصل';
    }
    
    if (!_hasInternet.value) {
      return 'متصل بدون إنترنت';
    }
    
    switch (_connectionType.value) {
      case ConnectivityResult.wifi:
        return 'متصل عبر WiFi';
      case ConnectivityResult.mobile:
        return 'متصل عبر البيانات الخلوية';
      case ConnectivityResult.ethernet:
        return 'متصل عبر Ethernet';
      default:
        return 'متصل';
    }
  }
  
  void _onConnectionRestored() {
    print('تم استعادة الاتصال');
    Get.snackbar(
      'الاتصال مستعاد',
      'تم استعادة الاتصال بالإنترنت',
      backgroundColor: Get.theme.colorScheme.primary,
      colorText: Get.theme.colorScheme.onPrimary,
      duration: const Duration(seconds: 2),
    );
    
    // إشعار الخدمات الأخرى باستعادة الاتصال
    Get.find<SyncService>().startSync();
  }
  
  void _onConnectionLost() {
    print('فقدان الاتصال');
    Get.snackbar(
      'فقدان الاتصال',
      'تم فقدان الاتصال بالإنترنت. التطبيق يعمل في الوضع المحلي',
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Get.theme.colorScheme.onError,
      duration: const Duration(seconds: 3),
    );
  }
  
  // فحص الاتصال يدوياً
  Future<bool> checkConnection() async {
    try {
      ConnectivityResult result = await _connectivity.checkConnectivity();
      _connectionType.value = result;
      _isConnected.value = result != ConnectivityResult.none;
      
      if (_isConnected.value) {
        bool hasInternet = await _internetChecker.hasConnection;
        _hasInternet.value = hasInternet;
        return hasInternet;
      }
      
      _hasInternet.value = false;
      return false;
    } catch (e) {
      print('خطأ في فحص الاتصال: $e');
      return false;
    }
  }
  
  // إظهار dialog حالة الاتصال
  void showConnectionDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('حالة الاتصال'),
        content: Obx(() => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الحالة: ${connectionStatus}'),
            const SizedBox(height: 8),
            Text('نوع الاتصال: ${_connectionType.value.name}'),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  _hasInternet.value ? Icons.wifi : Icons.wifi_off,
                  color: _hasInternet.value ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(_hasInternet.value ? 'متصل بالإنترنت' : 'غير متصل بالإنترنت'),
              ],
            ),
          ],
        )),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              checkConnection();
            },
            child: const Text('فحص مجدداً'),
          ),
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }
}

// خدمة المزامنة
class SyncService extends GetxService {
  final RxBool _isSyncing = false.obs;
  final RxList<String> _pendingOperations = <String>[].obs;
  
  bool get isSyncing => _isSyncing.value;
  List<String> get pendingOperations => _pendingOperations;
  
  Future<void> startSync() async {
    if (_isSyncing.value) return;
    
    try {
      _isSyncing.value = true;
      
      // مزامنة البيانات المحلية مع Supabase
      await _syncLocalData();
      
      print('تمت المزامنة بنجاح');
    } catch (e) {
      print('خطأ في المزامنة: $e');
    } finally {
      _isSyncing.value = false;
    }
  }
  
  Future<void> _syncLocalData() async {
    // TODO: تنفيذ منطق المزامنة الفعلي
    await Future.delayed(const Duration(seconds: 2));
  }
  
  void addPendingOperation(String operation) {
    _pendingOperations.add(operation);
  }
  
  void removePendingOperation(String operation) {
    _pendingOperations.remove(operation);
  }
}