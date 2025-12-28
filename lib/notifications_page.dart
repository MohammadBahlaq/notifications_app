import 'package:flutter/material.dart';
import 'package:notifications_app/notifications_service.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Flutter Notifications")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            ElevatedButton(
              onPressed: () {
                NotificationsService.instance.showNotification(
                  "Title Local Notifications",
                  "Body Local Notifications",
                );
              },
              child: Text("Send Local Notification"),
            ),
          ],
        ),
      ),
    );
  }
}
