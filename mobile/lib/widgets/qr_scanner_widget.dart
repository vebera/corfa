import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sizer/sizer.dart';

import '../core/app_export.dart';
import '../theme/app_theme.dart';
import 'custom_icon_widget.dart';

class QRScannerWidget extends StatefulWidget {
  final Function(String) onQRCodeScanned;
  final String? title;
  final String? subtitle;

  const QRScannerWidget({
    super.key,
    required this.onQRCodeScanned,
    this.title,
    this.subtitle,
  });

  @override
  State<QRScannerWidget> createState() => _QRScannerWidgetState();
}

class _QRScannerWidgetState extends State<QRScannerWidget> {
  MobileScannerController controller = MobileScannerController();
  bool isScanning = true;
  String? lastScannedCode;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty && isScanning) {
      final String? code = barcodes.first.rawValue;
      if (code != null && code != lastScannedCode) {
        setState(() {
          isScanning = false;
          lastScannedCode = code;
        });
        
        HapticFeedback.mediumImpact();
        widget.onQRCodeScanned(code);
      }
    }
  }

  void _toggleFlash() {
    controller.toggleTorch();
  }

  void _resumeScanning() {
    setState(() {
      isScanning = true;
      lastScannedCode = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          widget.title ?? 'Scan QR Code',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: _toggleFlash,
            icon: const Icon(Icons.flash_on, color: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          // Instructions
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(4.w),
            color: Colors.black,
            child: Column(
              children: [
                if (widget.subtitle != null) ...[
                  Text(
                    widget.subtitle!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 2.h),
                ],
                Text(
                  'Position the QR code within the frame to scan',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white60,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // QR Scanner
          Expanded(
            child: Stack(
              children: [
                MobileScanner(
                  controller: controller,
                  onDetect: _onDetect,
                ),

                // Scanning overlay
                if (isScanning)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.3),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppTheme.getSuccessColor(theme.brightness == Brightness.light).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Icon(
                                Icons.qr_code_scanner,
                                color: AppTheme.getSuccessColor(theme.brightness == Brightness.light),
                                size: 30,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Scanning...',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // Success overlay
                if (!isScanning && lastScannedCode != null)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.8),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: AppTheme.getSuccessColor(theme.brightness == Brightness.light).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(40),
                              ),
                              child: Icon(
                                Icons.check_circle,
                                color: AppTheme.getSuccessColor(theme.brightness == Brightness.light),
                                size: 40,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              'QR Code Scanned!',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              'Processing...',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            ElevatedButton.icon(
                              onPressed: _resumeScanning,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Scan Again'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.getSuccessColor(theme.brightness == Brightness.light),
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Bottom instructions
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(4.w),
            color: Colors.black,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildInstructionItem(
                      context,
                      Icons.qr_code,
                      'Point camera at QR code',
                    ),
                    _buildInstructionItem(
                      context,
                      Icons.center_focus_strong,
                      'Keep code in frame',
                    ),
                    _buildInstructionItem(
                      context,
                      Icons.flash_on,
                      'Use flash if needed',
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  'Make sure the QR code is clearly visible and well-lit',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white60,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(BuildContext context, IconData icon, String text) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white70,
          size: 20,
        ),
        SizedBox(height: 1.h),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white60,
            fontSize: 10,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
