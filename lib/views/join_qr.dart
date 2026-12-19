import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

void showJoinQr(BuildContext context, String className, String code) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(className),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 220,
            height: 220,
            child: QrImageView(
                data: code, size: 220, backgroundColor: Colors.white),
          ),
          const SizedBox(height: 8),
          Text('Join code: $code'),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
      ],
    ),
  );
}