import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:final_project_/features/box/home/presentation/ui/notification_bell.dart';
import 'package:final_project_/features/box/home/presentation/ui/home_screen.dart';
import 'package:final_project_/features/box/favorites/presentaction/ui/favorite.dart';
import 'package:final_project_/features/box/Addproperty/property_type/presentation/ui/property_type.dart';
import 'package:final_project_/features/box/profile_page/presentaction/ui/profile.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

class MessagesScreen extends StatefulWidget {
  final int activeChatIndex;
  final String receiverId;
  final String receiverName;
  final String receiverImage;

  const MessagesScreen({
    super.key,
    this.activeChatIndex = 0,
    required this.receiverId,
    required this.receiverName,
    required this.receiverImage,
  });

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  StreamSubscription<DatabaseEvent>? _unreadSubscription;

  int _activeChatIndex = -1;
  final int _currentIndex = 3;
  String ownerName = "Property Owner";
  String ownerImageVar = "";
  final String ownerRole = "Private Estate Consultant";

  final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";
  final TextEditingController messageController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  String searchQuery = "";
  String receiverPhone = "";

  String currentUserName =
      FirebaseAuth.instance.currentUser?.displayName ?? "User";
  String currentUserImage = FirebaseAuth.instance.currentUser?.photoURL ?? "";

  // Luxury colors
  final Color _ivoryBg = const Color(0xFFFBF9F6);
  final Color _charcoal = const Color(0xFF1E1E1E);
  final Color _subtext = const Color(0xFF8B8B8B);

  String get chatRoomId {
    if (currentUserId.isEmpty || widget.receiverId.isEmpty) return "dummy_room";
    List<String> ids = [currentUserId, widget.receiverId];
    ids.sort();
    return "${ids[0]}_${ids[1]}";
  }

  @override
  void initState() {
    super.initState();
    _activeChatIndex = widget.activeChatIndex;
    _tabController = TabController(length: 1, vsync: this);
    ownerImageVar = widget.receiverImage;
    _fetchOwnerData();
    loadReceiverPhone();
    if (_activeChatIndex == 1) {
      _listenAndResetUnreadCount();
    }

    searchController.addListener(() {
      setState(() {
        searchQuery = searchController.text;
      });
    });
  }

  Future<void> _fetchOwnerData() async {
    if (widget.receiverId.isEmpty) return;

    DatabaseReference userRef = FirebaseDatabase.instance
        .ref()
        .child("users")
        .child(widget.receiverId);

    final snapshot = await userRef.get();

    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      setState(() {
        ownerName = data["name"]?.toString().trim().isNotEmpty == true 
            ? data["name"] 
            : (widget.receiverName.isNotEmpty ? widget.receiverName : "Property Owner");
        ownerImageVar = data["image"]?.toString().trim().isNotEmpty == true
            ? data["image"]
            : widget.receiverImage;
      });
    } else {
      setState(() {
        ownerName = widget.receiverName.isNotEmpty ? widget.receiverName : "Property Owner";
        ownerImageVar = widget.receiverImage;
      });
    }
  }

  Future<void> loadReceiverPhone() async {
    if (widget.receiverId.isEmpty) return;
    final snapshot = await FirebaseDatabase.instance
        .ref()
        .child("users")
        .child(widget.receiverId)
        .child("phone")
        .get();

    if (snapshot.exists && snapshot.value != null) {
      setState(() {
        receiverPhone = snapshot.value.toString();
      });
    }
  }

  Future<void> makePhoneCall(String phoneNumber) async {
    final Uri uri = Uri.parse('tel:$phoneNumber');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _listenAndResetUnreadCount() {
    if (currentUserId.isNotEmpty && widget.receiverId.isNotEmpty) {
      _unreadSubscription = FirebaseDatabase.instance
          .ref()
          .child("chat_users")
          .child(currentUserId)
          .child(widget.receiverId)
          .child("unreadCount")
          .onValue
          .listen((event) {
        if (event.snapshot.exists && event.snapshot.value != null) {
          try {
            int count = (event.snapshot.value as num).toInt();
            if (count > 0) {
              FirebaseDatabase.instance
                  .ref()
                  .child("chat_users")
                  .child(currentUserId)
                  .child(widget.receiverId)
                  .child("unreadCount")
                  .set(0);
            }
          } catch (_) {}
        }
      });
    }
  }



  @override
  void dispose() {
    _unreadSubscription?.cancel();
    _tabController.dispose();
    messageController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: SafeArea(
          bottom: false,
          child: _activeChatIndex == 0 ? _buildChatList() : _buildActiveChat(),
        ),
      ),
      bottomNavigationBar: _activeChatIndex == 0 ? _buildBottomNavBar() : null,
    );
  }

  // ================= CHAT LIST =================

  Widget _buildChatList() {
    return Column(
      children: [
        _buildHeader(),
        _buildTabs(),
        _buildSearchBar(),
        Expanded(
          child: currentUserId.isEmpty
              ? _buildDummyChatList()
              : StreamBuilder(
                  stream: FirebaseDatabase.instance
                      .ref()
                      .child("chat_users")
                      .child(currentUserId)
                      .onValue,
                  builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
                    if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                      return _buildDummyChatList();
                    }

                    Map chats = snapshot.data!.snapshot.value as Map;
                    List chatList = chats.entries.toList();

                    // Filter conversations based on case-insensitive receiverName
                    if (searchQuery.isNotEmpty) {
                      chatList = chatList.where((entry) {
                        final chatData = Map<String, dynamic>.from(entry.value);
                        final String name = chatData["receiverName"]?.toString() ?? "";
                        return name.toLowerCase().contains(searchQuery.toLowerCase());
                      }).toList();
                    }

                    // Keep existing sorting by timestamp
                    chatList.sort((a, b) {
                      var aTime = a.value["timestamp"] ?? 0;
                      var bTime = b.value["timestamp"] ?? 0;
                      return bTime.compareTo(aTime);
                    });

                    // Show no users found state if search results are empty
                    if (chatList.isEmpty) {
                      return _buildNoUsersFoundState();
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.only(top: 10, bottom: 20),
                      itemCount: chatList.length,
                      separatorBuilder: (context, index) => Divider(
                        color: _charcoal.withOpacity(0.05),
                        height: 1,
                        indent: 90,
                        endIndent: 20,
                      ),
                      itemBuilder: (context, index) {
                        final data = Map<String, dynamic>.from(chatList[index].value);
                        return _buildChatListItem(data);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDummyChatList() {
    return _buildEmptyChatState();
  }

  Widget _buildChatListItem(Map<String, dynamic> data) {
    String image = data["receiverImage"] ?? "";
    String name = data["receiverName"] ?? "Unknown";
    String lastMsg = data["lastMessage"] ?? "";
    int unreadCount = data["unreadCount"] != null ? (data["unreadCount"] as num).toInt() : 0;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MessagesScreen(
              activeChatIndex: 1,
              receiverId: data["receiverId"] ?? "dummy",
              receiverName: name,
              receiverImage: image,
            ),
          ),
        ).then((_) {
          if (mounted) {
            setState(() {
              _activeChatIndex = 0;
            });
          }
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _charcoal.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: CircleAvatar(
                radius: 32,
                backgroundColor: _charcoal.withOpacity(0.05),
                backgroundImage: image.isNotEmpty ? NetworkImage(image) : null,
                child: image.isEmpty
                    ? Icon(Icons.person_outline, color: _charcoal, size: 30)
                    : null,
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        name,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _charcoal,
                        ),
                      ),
                      Text(
                        "Just now",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: _subtext,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lastMsg,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: _charcoal.withOpacity(0.6),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      if (unreadCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 20,
                            minHeight: 20,
                          ),
                          child: Center(
                            child: Text(
                              '$unreadCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 30, 24, 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: Icon(Icons.arrow_back_ios_new, color: _charcoal, size: 20),
              ),
              const SizedBox(width: 8),
              Text(
                "Messages",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: _charcoal,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const NotificationBell(isTapEnabled: false),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Theme(
        data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelPadding: const EdgeInsets.only(right: 16),
            labelColor: _charcoal,
            unselectedLabelColor: _subtext,
            indicatorColor: _charcoal,
            indicatorWeight: 2,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
            unselectedLabelStyle: GoogleFonts.inter(
              fontWeight: FontWeight.w500,
              fontSize: 15,
            ),
            tabs: const [
              Tab(text: "Private Chats"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: _charcoal.withOpacity(0.08)),
          boxShadow: [
            BoxShadow(
              color: _charcoal.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: _subtext, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
                style: GoogleFonts.inter(fontSize: 15, color: _charcoal),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Search",
                  hintStyle: GoogleFonts.inter(color: _subtext, fontSize: 15),
                ),
              ),
            ),
            if (searchQuery.isNotEmpty)
              GestureDetector(
                onTap: () {
                  searchController.clear();
                  setState(() {
                    searchQuery = "";
                  });
                },
                child: Icon(Icons.clear, color: _subtext, size: 18),
              ),
          ],
        ),
      ),
    );
  }

  // ================= ACTIVE CHAT =================

  Widget _buildActiveChat() {
    return Column(
      children: [
        _buildChatHeader(),
        Expanded(
          child: Stack(
            children: [
              Container(color: Colors.transparent),
              Column(
                children: [
                  Expanded(
                    child: currentUserId.isEmpty
                        ? _buildEmptyChatState()
                        : StreamBuilder(
                            stream: FirebaseDatabase.instance
                                .ref()
                                .child("messages")
                                .child(chatRoomId)
                                .onValue,
                            builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
                              if (!snapshot.hasData ||
                                  snapshot.data!.snapshot.value == null) {
                                return _buildEmptyChatState();
                              }

                              Map messages = snapshot.data!.snapshot.value as Map;
                              List messageList = messages.entries.toList();
                              messageList.sort((a, b) =>
                                  a.value["timestamp"].compareTo(b.value["timestamp"]));

                              return ListView.builder(
                                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                                itemCount: messageList.length,
                                itemBuilder: (context, index) {
                                  final data = Map<String, dynamic>.from(
                                    messageList[index].value,
                                  );
                                  bool isMe = data["senderId"] == currentUserId;
                                  return _messageBubble(data["message"] ?? "", isMe);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildMessageInput(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyChatState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 48, color: _subtext.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              "No messages yet. Start a conversation.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: _subtext,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatHeader() {
    String image = ownerImageVar.isNotEmpty ? ownerImageVar : widget.receiverImage;
    String name = ownerName.isNotEmpty && ownerName != "Owner"
        ? ownerName
        : widget.receiverName;
    if (name.isEmpty || name == "Owner") name = "Property Owner";

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 15, 20, 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        boxShadow: [
          BoxShadow(
            color: _charcoal.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
        border: Border(bottom: BorderSide(color: _charcoal.withOpacity(0.05))),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Icon(Icons.arrow_back_ios_new, color: _charcoal, size: 20),
          ),
          Stack(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: _charcoal.withOpacity(0.05),
                backgroundImage: image.isNotEmpty
                    ? NetworkImage(image)
                    : null,
                child: image.isEmpty
                    ? Icon(Icons.person_outline, color: _charcoal, size: 24)
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ADE80),
                    shape: BoxShape.circle,
                    border: Border.all(color: _ivoryBg, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.playfairDisplay(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: _charcoal,
                  ),
                ),
                Text(
                  ownerRole,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    color: _subtext,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              if (receiverPhone.isNotEmpty) {
                makePhoneCall(receiverPhone);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Phone number not available"),
                  ),
                );
              }
            },
            child: Icon(Icons.call_outlined, color: _charcoal, size: 22),
          ),
          const SizedBox(width: 16),
          Icon(Icons.videocam_outlined, color: _charcoal, size: 24),
          const SizedBox(width: 12),
          Icon(Icons.more_vert, color: _charcoal, size: 22),
        ],
      ),
    );
  }



  Widget _messageBubble(String text, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: isMe ? _charcoal : Colors.white,
          gradient: isMe
              ? const LinearGradient(
                  colors: [Color(0xFF333333), Color(0xFF1A1A1A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          borderRadius: BorderRadius.circular(20).copyWith(
            bottomRight:
                isMe ? const Radius.circular(6) : const Radius.circular(20),
            bottomLeft:
                !isMe ? const Radius.circular(6) : const Radius.circular(20),
          ),
          boxShadow: !isMe
              ? [
                  BoxShadow(
                    color: _charcoal.withOpacity(0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  )
                ]
              : null,
          border: !isMe ? Border.all(color: _charcoal.withOpacity(0.05)) : null,
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            color: isMe ? Colors.white : _charcoal,
            fontSize: 15,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            border:
                Border(top: BorderSide(color: Colors.white.withOpacity(0.5))),
          ),
          child: Row(
            children: [
              Icon(Icons.add_circle_outline, color: _subtext, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: _ivoryBg,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: _charcoal.withOpacity(0.1)),
                  ),
                  child: TextField(
                    controller: messageController,
                    style: GoogleFonts.inter(fontSize: 15, color: _charcoal),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: "Compose a refined response...",
                      hintStyle:
                          GoogleFonts.inter(color: _subtext, fontSize: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.mic_none, color: _subtext, size: 26),
              const SizedBox(width: 12),
              InkWell(
                onTap: () async {
                  if (messageController.text.trim().isEmpty) return;
                  if (currentUserId.isEmpty) {
                    messageController.clear();
                    return;
                  }

                  String message = messageController.text.trim();

                  DatabaseReference messageRef = FirebaseDatabase.instance
                      .ref()
                      .child("messages")
                      .child(chatRoomId)
                      .push();

                  await messageRef.set({
                    "senderId": currentUserId,
                    "receiverId": widget.receiverId,
                    "message": message,
                    "timestamp": DateTime.now().millisecondsSinceEpoch,
                  });

                  DatabaseReference currentUserRef = FirebaseDatabase.instance
                      .ref()
                      .child("users")
                      .child(currentUserId);
                  final currentUserSnapshot = await currentUserRef.get();

                  String senderName = "User";
                  String senderImage = "";
                  if (currentUserSnapshot.exists) {
                    final currentUserData = Map<String, dynamic>.from(
                        currentUserSnapshot.value as Map);
                    senderName = currentUserData["name"] ?? "User";
                    senderImage = currentUserData["image"] ?? "";
                  }

                  DatabaseReference receiverRef = FirebaseDatabase.instance
                      .ref()
                      .child("users")
                      .child(widget.receiverId);
                  final receiverSnapshot = await receiverRef.get();

                  String receiverName = widget.receiverName;
                  String receiverImage = widget.receiverImage;
                  if (receiverSnapshot.exists) {
                    final receiverData = Map<String, dynamic>.from(
                        receiverSnapshot.value as Map);
                    receiverName = receiverData["name"]?.toString().trim().isNotEmpty == true
                        ? receiverData["name"]
                        : widget.receiverName;
                    receiverImage = receiverData["image"] ?? "";
                  }

                  // Transaction for Sender's chat node
                  DatabaseReference senderChatRef = FirebaseDatabase.instance
                      .ref()
                      .child("chat_users")
                      .child(currentUserId)
                      .child(widget.receiverId);

                  await senderChatRef.runTransaction((Object? value) {
                    Map<String, dynamic> chatData = {};
                    if (value != null) {
                      chatData = Map<String, dynamic>.from(value as Map);
                    }

                    chatData["receiverId"] = widget.receiverId;
                    chatData["receiverName"] = receiverName;
                    chatData["receiverImage"] = receiverImage;
                    chatData["lastMessage"] = message;
                    chatData["timestamp"] = DateTime.now().millisecondsSinceEpoch;
                    chatData["unreadCount"] = 0; // Sender is actively in the chat, so unread count is 0

                    return Transaction.success(chatData);
                  });

                  // Transaction for Receiver's chat node
                  DatabaseReference receiverChatRef = FirebaseDatabase.instance
                      .ref()
                      .child("chat_users")
                      .child(widget.receiverId)
                      .child(currentUserId);

                  await receiverChatRef.runTransaction((Object? value) {
                    Map<String, dynamic> chatData = {};
                    if (value != null) {
                      chatData = Map<String, dynamic>.from(value as Map);
                    }

                    int currentUnread = chatData["unreadCount"] != null
                        ? (chatData["unreadCount"] as num).toInt()
                        : 0;

                    chatData["receiverId"] = currentUserId;
                    chatData["receiverName"] = senderName;
                    chatData["receiverImage"] = senderImage;
                    chatData["lastMessage"] = message;
                    chatData["timestamp"] = DateTime.now().millisecondsSinceEpoch;
                    chatData["unreadCount"] = currentUnread + 1;

                    return Transaction.success(chatData);
                  });

                  // Also increment global notifications unread count for backwards-compatibility
                  if (widget.receiverId.isNotEmpty) {
                    DatabaseReference notificationRef = FirebaseDatabase.instance
                        .ref()
                        .child("notifications")
                        .child(widget.receiverId)
                        .child("unreadMessages");

                    await notificationRef.runTransaction((Object? value) {
                      if (value == null) {
                        return Transaction.success(1);
                      }
                      int currentCount = value as int;
                      return Transaction.success(currentCount + 1);
                    });
                  }

                  messageController.clear();
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _charcoal,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _charcoal.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: const Icon(Icons.arrow_upward,
                      color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= BOTTOM NAV =================

  Widget _buildBottomNavBar() {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          currentIndex: _currentIndex,
          selectedItemColor: Colors.white,
          unselectedItemColor: const Color(0xFF07152B),
          showSelectedLabels: false,
          showUnselectedLabels: false,
          elevation: 0,
          onTap: (index) {
            if (index == _currentIndex) return;
            if (index == 0) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
              );
            } else if (index == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const favorites_page()),
              );
            } else if (index == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PropertyTypes()),
              );
            } else if (index == 3) {
              // Already on messages
            } else if (index == 4) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const Profile_page()),
              );
            }
          },
          items: [
            _buildBottomNavItem(Icons.home_outlined, 0),
            _buildBottomNavItem(Icons.favorite_border, 1),
            _buildBottomNavItem(Icons.add_box_outlined, 2),
            _buildBottomNavItem(Icons.chat_bubble_outline, 3),
            _buildBottomNavItem(Icons.person_outline, 4),
          ],
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildBottomNavItem(IconData icon, int index) {
    bool isSelected = _currentIndex == index;
    const Color darkNavy = Color(0xFF07152B);
    return BottomNavigationBarItem(
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? darkNavy : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : darkNavy.withOpacity(0.6),
        ),
      ),
      label: "",
    );
  }

  Widget _buildNoUsersFoundState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 60, color: _subtext.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            "No users found",
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: _charcoal,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "No conversations match \"$searchQuery\"",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: _subtext,
            ),
          ),
        ],
      ),
    );
  }
}
