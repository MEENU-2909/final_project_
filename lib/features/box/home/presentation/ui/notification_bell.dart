import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:final_project_/features/box/message/presentation/ui/message.dart';

class NotificationBell extends StatelessWidget {
  final bool isTapEnabled;
  final VoidCallback? onTap;

  const NotificationBell({
    super.key,
    this.isTapEnabled = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const Color darkNavy = Color(0xFF07152B);
    final currentUser = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DatabaseEvent>(
      stream: currentUser != null
          ? FirebaseDatabase.instance
              .ref("chat_users")
              .child(currentUser.uid)
              .onValue
          : const Stream.empty(),
      builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
        int unreadCount = 0;
        if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
          try {
            final data = snapshot.data!.snapshot.value as Map;
            for (var value in data.values) {
              if (value is Map && value["unreadCount"] != null) {
                unreadCount += (value["unreadCount"] as num).toInt();
              }
            }
          } catch (_) {}
        }

        final countText = unreadCount > 99 ? "99+" : "$unreadCount";

        Widget bellIcon = Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.notifications_none,
            color: darkNavy,
          ),
        );

        return GestureDetector(
          onTap: isTapEnabled
              ? (onTap ??
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MessagesScreen(
                          activeChatIndex: 0,
                          receiverId: "",
                          receiverName: "",
                          receiverImage: "",
                        ),
                      ),
                    );
                  })
              : null,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              bellIcon,
              Positioned(
                top: -2,
                right: -2,
                child: AnimatedScale(
                  scale: unreadCount > 0 ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutBack,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Center(
                      child: Text(
                        countText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
