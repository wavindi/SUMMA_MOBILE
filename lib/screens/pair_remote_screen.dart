import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:go_router/go_router.dart';
import '../models/match_config.dart';
import '../services/ble_service.dart';
import '../theme/app_theme.dart';
import '../widgets/anim.dart';
import '../widgets/primary_button.dart';

class PairRemoteScreen extends StatefulWidget {
  final MatchConfig config;
  const PairRemoteScreen({super.key, required this.config});
  @override
  State<PairRemoteScreen> createState() => _PairRemoteScreenState();
}

class _PairRemoteScreenState extends State<PairRemoteScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  final BleService _bleService = BleService();
  
  BluetoothConnectionState _connectionState = BluetoothConnectionState.disconnected;
  List<ScanResult> _scanResults = [];
  StreamSubscription? _scanSub;
  StreamSubscription? _connSub;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat();
    
    _connSub = _bleService.connectionState.listen((state) {
      if (mounted) setState(() => _connectionState = state);
    });

    _scanSub = FlutterBluePlus.scanResults.listen((results) {
      if (mounted) {
        setState(() {
          _scanResults = results.where((r) {
            final deviceName = r.device.platformName.isNotEmpty 
                ? r.device.platformName 
                : r.advertisementData.localName;
            return deviceName == BleService.targetDeviceName || 
                   r.advertisementData.serviceUuids.contains(Guid(BleService.serviceUuid));
          }).toList();
        });
      }
    });

    _initBle();
  }

  Future<void> _initBle() async {
    bool granted = await _bleService.requestPermissions();
    if (granted) _startScan();
  }

  void _startScan() async {
    setState(() => _isScanning = true);
    await _bleService.startScan();
    if (mounted) setState(() => _isScanning = false);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scanSub?.cancel();
    _connSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = _connectionState == BluetoothConnectionState.connected;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.gold), onPressed: () => context.pop()),
        title: const Text('PAIR YOUR REMOTE', style: TextStyle(
          fontFamily: 'Anton', fontSize: 18, fontStyle: FontStyle.italic, color: AppColors.gold, letterSpacing: 2)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (!isConnected) ...[
              FadeSlideIn(
                delay: const Duration(milliseconds: 50),
                child: SecondaryButton(
                  label: 'SKIP & START WITHOUT REMOTE',
                  onPressed: () => context.go('/score', extra: widget.config),
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),
            FadeSlideIn(
              delay: const Duration(milliseconds: 100),
              child: SizedBox(
                height: 220,
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) => CustomPaint(
                    painter: _RadarPainter(_ctrl.value, active: _isScanning || isConnected),
                    child: Center(child: Icon(
                      isConnected ? Icons.bluetooth_connected : Icons.bluetooth_searching, 
                      color: isConnected ? AppColors.ok : AppColors.gold, 
                      size: 38,
                    )),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            FadeSlideIn(
              delay: const Duration(milliseconds: 200),
              child: Center(child: Text(
                isConnected ? 'REMOTE CONNECTED AND READY!' : (_isScanning ? 'SEARCHING FOR PADEL REMOTE…' : 'SCAN COMPLETE.'),
                style: const TextStyle(fontFamily: 'Anton', color: AppColors.muted, fontSize: 13, fontStyle: FontStyle.italic, letterSpacing: 1))),
            ),
            const SizedBox(height: 22),
            FadeSlideIn(
              delay: const Duration(milliseconds: 300),
              child: Align(alignment: Alignment.centerLeft, child: Text(
                isConnected ? 'PAIRED DEVICE' : 'AVAILABLE DEVICES',
                style: const TextStyle(fontFamily: 'Anton', color: AppColors.gold, fontSize: 12, fontStyle: FontStyle.italic, letterSpacing: 2))),
            ),
            const SizedBox(height: 10),
            
            if (isConnected)
              FadeSlideIn(
                delay: const Duration(milliseconds: 400),
                child: _DeviceTile(name: BleService.targetDeviceName, sub: 'Connected', isConnected: true, onTap: () {}),
              )
            else if (_scanResults.isEmpty)
              const FadeSlideIn(
                delay: Duration(milliseconds: 400),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: Text("NO PADEL REMOTES FOUND.", style: TextStyle(
                    fontFamily: 'Anton', color: AppColors.muted, fontStyle: FontStyle.italic, letterSpacing: 1))),
                ),
              )
            else
              for (var i = 0; i < _scanResults.length; i++) ...[
                FadeSlideIn(
                  delay: Duration(milliseconds: 400 + (i * 100)),
                  child: _DeviceTile(
                    name: _scanResults[i].device.platformName.isEmpty ? "Unknown Remote" : _scanResults[i].device.platformName,
                    sub: 'Signal: ${_scanResults[i].rssi} dBm',
                    onTap: () => _bleService.startScan(),
                  ),
                ),
                const SizedBox(height: 10),
              ],

            const SizedBox(height: 24),
            FadeSlideIn(
              delay: const Duration(milliseconds: 600),
              child: PrimaryButton(
                label: isConnected ? 'CONTINUE TO SCOREBOARD' : 'SCAN AGAIN', 
                icon: isConnected ? Icons.arrow_forward : Icons.refresh,
                onPressed: isConnected ? () => context.go('/score', extra: widget.config) : _startScan,
              ),
            ),

          ]),
        ),
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  final String name, sub;
  final VoidCallback onTap;
  final bool isConnected;
  const _DeviceTile({required this.name, required this.sub, required this.onTap, this.isConnected = false});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isConnected ? AppColors.ok.withValues(alpha: 0.5) : AppColors.gold.withValues(alpha: 0.3)),
          ),
          child: Row(children: [
            Container(width: 38, height: 38, decoration: BoxDecoration(
              color: isConnected ? AppColors.ok.withValues(alpha: 0.1) : AppColors.gold.withValues(alpha: 0.15), 
              borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.settings_remote, color: isConnected ? AppColors.ok : AppColors.gold, size: 20)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: const TextStyle(
                fontFamily: 'Anton', color: AppColors.text, fontStyle: FontStyle.italic, letterSpacing: 1)),
              const SizedBox(height: 2),
              Text(sub, style: TextStyle(
                fontFamily: 'Anton', color: isConnected ? AppColors.ok : AppColors.muted, fontSize: 11, fontStyle: FontStyle.italic)),
            ])),
            Icon(isConnected ? Icons.check_circle : Icons.chevron_right, color: isConnected ? AppColors.ok : AppColors.gold),
          ]),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double t;
  final bool active;
  _RadarPainter(this.t, {this.active = true});
  @override
  void paint(Canvas canvas, Size size) {
    if (!active) return;
    final center = size.center(Offset.zero);
    final maxR = size.shortestSide / 2;
    for (var i = 0; i < 3; i++) {
      final p = ((t + i / 3) % 1.0);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = AppColors.gold.withValues(alpha: (1 - p) * 0.55);
      canvas.drawCircle(center, maxR * p, paint);
    }
    final core = Paint()..color = AppColors.gold.withValues(alpha: 0.18);
    canvas.drawCircle(center, 46, core);
  }
  @override
  bool shouldRepaint(covariant _RadarPainter old) => old.t != t || old.active != active;
}
