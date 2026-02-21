import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class UserNotificationsPage extends StatelessWidget {
  final String? userId;
  const UserNotificationsPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final notifRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('createdAt', descending: true);

    return Scaffold(
      appBar: AppBar(title: const Text("Notifications")),
      body: StreamBuilder<QuerySnapshot>(
        stream: notifRef.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();

          final notifications = snapshot.data!.docs;

          if (notifications.isEmpty) {
            return const Center(child: Text("No notifications"));
          }

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notif = notifications[index];
              final isRead = notif['isRead'] ?? false;

              return ListTile(
                title: Text(notif['title']),
                subtitle: Text(notif['body']),
                trailing: isRead
                    ? null
                    : const Icon(Icons.circle, color: Colors.blue, size: 10),
                onTap: () {
                  // Mark as read
                  notif.reference.update({'isRead': true});
                },
              );
            },
          );
        },
      ),
    );
  }
}