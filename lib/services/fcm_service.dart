import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class FcmService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> init(BuildContext context) async {
    try {
      await _messaging.requestPermission();
      final token = await _messaging.getToken();
      final uid = FirebaseAuth.instance.currentUser?.uid;

      if (token != null && uid != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'fcmToken': token,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      FirebaseMessaging.onMessage.listen((message) {
        final title = message.notification?.title ?? 'Order Update';
        final body = message.notification?.body ?? '';
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('$title: $body')));
        }
      });
    } catch (_) {
      // Safely ignore on unsupported browsers or emulators without Play Services.
    }
  }
}
