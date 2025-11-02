import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class ChatScreen extends StatefulWidget {
  final String userId; // Mỗi sinh viên có UID riêng
  final String studentName; // 👈 Thêm thuộc tính tên sinh viên

  const ChatScreen({
    super.key,
    required this.userId,
    required this.studentName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void sendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    final messageText = _controller.text.trim();

    final chatRef = FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.userId);

    // 🟢 Thêm tin nhắn vào subcollection
    await chatRef.collection('messages').add({
      'text': messageText,
      'sender': 'user',
      'senderName': widget.studentName, // 👈 Lưu tên người gửi
      'createdAt': Timestamp.now(),
    });

    // 🟢 Cập nhật thông tin chat chính (để admin xem danh sách)
    await chatRef.set({
      'userId': widget.userId,
      'studentName': widget.studentName, // 👈 Thêm tên sinh viên
      'lastMessage': messageText,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));

    _controller.clear();

    // Auto scroll to bottom
    await Future.delayed(const Duration(milliseconds: 100));
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void sendQuickMessage(String text) {
    _controller.text = text;
    sendMessage();
  }

  @override
  Widget build(BuildContext context) {
    final messagesRef = FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.userId)
        .collection('messages')
        .orderBy('createdAt', descending: true);

    return Scaffold(
      appBar: AppBar(
        title: Text('💬 Chat với Quản trị viên (${widget.studentName})'),
        backgroundColor: Colors.indigo,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Stream tin nhắn realtime
          Expanded(
            child: StreamBuilder(
              stream: messagesRef.snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                return ListView.builder(
                  reverse: true,
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 8,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (ctx, i) {
                    final msg = messages[i];
                    final isMe = msg['sender'] == 'user';
                    final alignment = isMe
                        ? Alignment.centerRight
                        : Alignment.centerLeft;
                    final bubbleColor = isMe
                        ? Colors.indigo.shade100
                        : Colors.grey.shade300;

                    return Align(
                      alignment: alignment,
                      child:
                          Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.all(12),
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.75,
                                ),
                                decoration: BoxDecoration(
                                  color: bubbleColor,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(14),
                                    topRight: const Radius.circular(14),
                                    bottomLeft: Radius.circular(isMe ? 14 : 0),
                                    bottomRight: Radius.circular(isMe ? 0 : 14),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 4,
                                      offset: const Offset(2, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  msg['text'],
                                  style: GoogleFonts.lato(fontSize: 16),
                                ),
                              )
                              .animate()
                              .fadeIn(duration: 250.ms)
                              .slideX(begin: isMe ? 0.3 : -0.3),
                    );
                  },
                );
              },
            ),
          ),

          // Quick Replies
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            color: Colors.grey.shade100,
            child: Wrap(
              spacing: 8,
              children: [
                _quickReplyChip('Xin chào 👋'),
                _quickReplyChip('Cho em hỏi về giá phòng ạ'),
                _quickReplyChip('Em muốn đăng ký ở KTX'),
              ],
            ),
          ),

          // Ô nhập tin nhắn
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.white,
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Nhập tin nhắn...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.indigo),
                    onPressed: () async {
                      EasyLoading.show(status: 'Đang gửi...');
                      await Future.delayed(const Duration(milliseconds: 200));
                      sendMessage();
                      EasyLoading.dismiss();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickReplyChip(String text) {
    return ActionChip(
      label: Text(text),
      onPressed: () => sendQuickMessage(text),
      backgroundColor: Colors.indigo.shade50,
      labelStyle: const TextStyle(color: Colors.indigo),
    );
  }
}
