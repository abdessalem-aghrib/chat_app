import 'package:chat_app/widgets/message_bubble.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChatMessages extends StatelessWidget {
  const ChatMessages({super.key});

  @override
  Widget build(BuildContext context) {
    var currentUser = FirebaseAuth.instance.currentUser;

    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection("messages")
          .orderBy("created_at", descending: true)
          .snapshots(),
      builder: (ctx, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError ||
            !snapshot.hasData ||
            snapshot.data!.docs.isEmpty) {
          return Center(child: Text("No messages found"));
        }

        var messages = snapshot.data!.docs;

        return ListView.builder(
          itemCount: messages.length,
          reverse: true,
          itemBuilder: (ctx, index) {
            var message = messages[index].data();
            var nexMessage = index + 1 < messages.length
                ? messages[index + 1].data()
                : null;

            var userId = message["user_id"];
            var nextUserId = nexMessage != null ? nexMessage["user_id"] : null;

            bool nextUserIsSame = userId == nextUserId;

            bool isMe = currentUser!.uid == message["user_id"];

            if (nextUserIsSame) {
              return MessageBubble.next(message: message["text"], isMe: isMe);
            } else {
              return MessageBubble.first(
                message: message["text"],
                isMe: isMe,
                name: message["name"],
              );
            }
          },
        );
      },
    );
  }
}
