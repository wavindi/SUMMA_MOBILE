import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/remote_code.dart';

/// Service responsible for managing Bluetooth Low Energy (BLE) connectivity 
/// with the Padel Remote (ESP32).
class BleService {
  // Singleton instance
  static final BleService instance = BleService._internal();
  BleService._internal();
  factory BleService() => instance;

  // Constants for Hardware UUIDs
  static const String serviceUuid = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
  static const String characteristicUuid = "beb5483e-36e1-4688-b7f5-ea07361b26a8";
  static const String targetDeviceName = "Padel Remote";

  // State Management
  BluetoothDevice? _device;
  StreamSubscription? _connectionStateSub;
  StreamSubscription? _notificationSub;

  // Reactive Controllers
  final _remoteStreamController = StreamController<RemoteCode>.broadcast();
  final _connectionStateController = StreamController<BluetoothConnectionState>.broadcast();

  // Public Streams
  Stream<RemoteCode> get remoteStream => _remoteStreamController.stream;
  Stream<BluetoothConnectionState> get connectionState => _connectionStateController.stream;

  /// Robust permission request flow for Android 13+ (API 33+)
  Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      // Android 13+ requires explicit scan and connect permissions
      final statuses = await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.location, // Often required for scanning on some Android versions
      ].request();

      final scanGranted = statuses[Permission.bluetoothScan]?.isGranted ?? false;
      final connectGranted = statuses[Permission.bluetoothConnect]?.isGranted ?? false;

      if (!scanGranted || !connectGranted) {
        print("BLE Permissions denied. Scan: $scanGranted, Connect: $connectGranted");
        return false;
      }
    }
    return true;
  }

  /// Starts scanning for the specific SERVICE_UUID.
  Future<void> startScan() async {
    print("Starting scan for Service: $serviceUuid");

    // Clear previous scan results
    if (FlutterBluePlus.isScanningNow) {
      await FlutterBluePlus.stopScan();
    }

    // Start scanning. We'll be more lenient with filters to ensure we find the device.
    try {
      await FlutterBluePlus.startScan(
        // We can filter by service, but some devices don't advertise it correctly.
        // If it fails, we can try scanning without filters.
        withServices: [Guid(serviceUuid)],
        timeout: const Duration(seconds: 15),
      );
    } catch (e) {
      print("Error starting scan: $e");
      return;
    }

    // Listen to results and connect to the first match
    StreamSubscription? scanSub;
    scanSub = FlutterBluePlus.scanResults.listen((results) {
      for (ScanResult r in results) {
        final deviceName = r.device.platformName.isNotEmpty 
            ? r.device.platformName 
            : r.advertisementData.localName;
            
        final hasService = r.advertisementData.serviceUuids.contains(Guid(serviceUuid));
        
        if (deviceName == targetDeviceName || hasService) {
          print("Found Padel Remote! Device: $deviceName, Address: ${r.device.remoteId}");
          scanSub?.cancel();
          FlutterBluePlus.stopScan();
          _connectToDevice(r.device);
          break;
        }
      }
    });
  }

  /// Internal method to handle connection and service discovery.
  Future<void> _connectToDevice(BluetoothDevice device) async {
    _device = device;

    // Monitor connection state
    _connectionStateSub?.cancel();
    _connectionStateSub = device.connectionState.listen((state) {
      print("Connection State Change: $state");
      _connectionStateController.add(state);
      
      if (state == BluetoothConnectionState.disconnected) {
        print("Device disconnected. Attempting auto-reconnect...");
        _reconnect();
      }
    });

    try {
      // Use autoConnect: false for more reliable initial connection feedback
      await device.connect(autoConnect: false, license: License.free);
      
      // Discover Services
      List<BluetoothService> services = await device.discoverServices();
      for (var service in services) {
        if (service.uuid == Guid(serviceUuid)) {
          print("Service found: ${service.uuid}");
          for (var char in service.characteristics) {
            if (char.uuid == Guid(characteristicUuid)) {
              print("Characteristic found: ${char.uuid}");
              _setupNotifications(char);
              return;
            }
          }
        }
      }
      print("Required service/characteristic not found on this device.");
    } catch (e) {
      print("Connection error: $e");
    }
  }

  /// Enables notifications and maps the lastValueStream to RemoteCode.
  Future<void> _setupNotifications(BluetoothCharacteristic characteristic) async {
    try {
      await characteristic.setNotifyValue(true);
      
      _notificationSub?.cancel();
      _notificationSub = characteristic.lastValueStream.listen((value) {
        if (value.isEmpty) return;
        
        print("Raw BLE Data: $value");

        // Decode UTF-8 Payload: "TEAM|ACTION"
        try {
          final decoded = utf8.decode(value);
          print("BLE Payload Received: $decoded");

          final parts = decoded.split('|');
          if (parts.length < 2) {
            print("Invalid payload format: $decoded");
            return;
          }

          final teamPart = parts[0].trim().toLowerCase();
          final actionPart = parts[1].trim().toLowerCase();

          // Map string action to Enum
          RemoteCode code;
          if (actionPart == 'addpoint') {
            if (teamPart == 'team1') {
              code = RemoteCode.addPointA;
            } else if (teamPart == 'team2') {
              code = RemoteCode.addPointB;
            } else {
              code = RemoteCode.unknown;
            }
          } else if (actionPart == 'subtractpoint') {
            code = RemoteCode.subtractPoint;
          } else if (actionPart == 'reset') {
            code = RemoteCode.reset;
          } else {
            code = RemoteCode.unknown;
          }

          _remoteStreamController.add(code);
        } catch (e) {
          print("Decoding error: $e");
          _remoteStreamController.add(RemoteCode.unknown);
        }
      });
    } catch (e) {
      print("Failed to setup notifications: $e");
    }
  }

  /// Basic auto-reconnection logic
  void _reconnect() {
    if (_device != null) {
      _device!.connect(autoConnect: false, license: License.free).catchError((e) => print("Reconnect failed: $e"));
    }
  }

  /// Clean up resources to avoid memory leaks.
  void dispose() {
    _connectionStateSub?.cancel();
    _notificationSub?.cancel();
    _device?.disconnect();
    _remoteStreamController.close();
    _connectionStateController.close();
  }
}
