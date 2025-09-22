import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../notification/notification.dart';
import 'media_viewers.dart';

// Main Channel Screen that shows list of channels
class UnifiedChannelScreen extends StatefulWidget {
  const UnifiedChannelScreen({super.key});

  @override
  _UnifiedChannelScreenState createState() => _UnifiedChannelScreenState();
}

class _UnifiedChannelScreenState extends State<UnifiedChannelScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _channelNameController = TextEditingController();
  bool _isPrivateChannel = false;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _channels = [
    {'name': 'general', 'isPrivate': false, 'members': 5},
    {'name': 'random', 'isPrivate': false, 'members': 3},
    {'name': 'announcements', 'isPrivate': true, 'members': 10},
    {'name': 'development', 'isPrivate': true, 'members': 8},
    {'name': 'design', 'isPrivate': true, 'members': 4},
  ];

  final List<Map<String, dynamic>> _members = [];

  @override
  void initState() {
    super.initState();
    _loadInitialMembers();
  }

  Future<void> _loadInitialMembers() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() {
        _members.addAll([
          {'email': 'user1@example.com', 'name': 'John Doe', 'role': 'admin'},
          {
            'email': 'user2@example.com',
            'name': 'Jane Smith',
            'role': 'member',
          },
          {
            'email': 'user3@example.com',
            'name': 'Bob Johnson',
            'role': 'member',
          },
        ]);
      });
    }
  }

  void _showCreateChannelDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Create New Channel'),
            content: SingleChildScrollView(
              child: StatefulBuilder(
                builder:
                    (context, setDialogState) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          style: const TextStyle(color: Colors.black),
                          controller: _channelNameController,
                          decoration: const InputDecoration(
                            labelText: 'Channel Name',
                            hintText: 'e.g., project-discussion',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Checkbox(
                              value: _isPrivateChannel,
                              onChanged: (value) {
                                setDialogState(() {
                                  _isPrivateChannel = value ?? false;
                                });
                              },
                            ),
                            const Text('Make private'),
                            const SizedBox(width: 8),
                            const Icon(Icons.lock, size: 16),
                            const Expanded(
                              child: Text(
                                'Private channels can only be joined by invitation',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                onPressed: _createChannel,
                child:
                    _isLoading
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                        : const Text(
                          'Create',
                          style: TextStyle(color: Colors.white),
                        ),
              ),
            ],
          ),
    );
  }

  Future<void> _createChannel() async {
    final channelName = _channelNameController.text.trim();
    if (channelName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a channel name')),
      );
      return;
    }

    if (_channels.any((c) => c['name'] == channelName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A channel with this name already exists'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() {
        _channels.add({
          'name': channelName,
          'isPrivate': _isPrivateChannel,
          'members': 1,
        });
        _isLoading = false;
        _channelNameController.clear();
        _isPrivateChannel = false;
      });

      // Send notification for channel creation
      Provider.of<NotificationService>(context, listen: false).addNotification(
        AppNotification(
          title: 'Channel Created',
          body: 'You created channel #$channelName',
          timestamp: DateTime.now(),
        ),
      );
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Channel #$channelName created successfully!')),
      );
    }
  }

  void _showInviteDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'Invite to Workspace',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Send an invitation to join this workspace',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      hintText: 'name@example.com',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'CANCEL',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                onPressed: () {
                  if (_emailController.text.isNotEmpty) {
                    _addMember();
                    Navigator.pop(context);
                  }
                },
                child: const Text(
                  'SEND INVITE',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  void _addMember() {
    if (_emailController.text.isNotEmpty) {
      final invitedName = _emailController.text.split('@')[0];
      setState(() {
        _members.add({
          'email': _emailController.text,
          'name': invitedName,
          'role': 'member',
        });
        _emailController.clear();
      });
      // Send notification for user invitation
      Provider.of<NotificationService>(context, listen: false).addNotification(
        AppNotification(
          title: 'User Invited',
          body: 'You invited $invitedName to the workspace',
          timestamp: DateTime.now(),
        ),
      );
    }
  }

  void _showDirectMessageInviteDialog() {
    final TextEditingController emailController = TextEditingController();
    bool isLoading = false;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder:
              (context, setState) => AlertDialog(
                title: const Text('Invite to Direct Message'),
                content: TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'Enter user email',
                    border: OutlineInputBorder(),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    onPressed:
                        isLoading
                            ? null
                            : () async {
                              final email = emailController.text.trim();
                              if (email.isEmpty || !email.contains('@')) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Please enter a valid email address',
                                    ),
                                  ),
                                );
                                return;
                              }
                              setState(() => isLoading = true);
                              await Future.delayed(const Duration(seconds: 1));
                              setState(() => isLoading = false);
                              Navigator.pop(context);
                              Provider.of<NotificationService>(
                                context,
                                listen: false,
                              ).addNotification(
                                AppNotification(
                                  title: 'Direct Chat Invite',
                                  body: 'You invited $email to a direct chat',
                                  timestamp: DateTime.now(),
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Direct message invite sent to $email',
                                  ),
                                ),
                              );
                            },
                    child:
                        isLoading
                            ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                            : const Text(
                              'Send Invite',
                              style: TextStyle(color: Colors.white),
                            ),
                  ),
                ],
              ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Channels',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        elevation: 1,
        backgroundColor: Colors.purple.shade300,
        foregroundColor: Colors.white,
        actions: [
          // Notification button
          Consumer<NotificationService>(
            builder: (context, notificationService, _) {
              int count = notificationService.notifications.length;
              return IconButton(
                icon: Stack(
                  children: [
                    const Icon(Icons.notifications, color: Colors.white),
                    if (count > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationScreen(),
                    ),
                  );
                },
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'invite_workspace') {
                _showInviteDialog();
              } else if (value == 'invite_dm') {
                _showDirectMessageInviteDialog();
              }
            },
            itemBuilder:
                (context) => [
                  const PopupMenuItem(
                    value: 'invite_workspace',
                    child: Row(
                      children: [
                        Icon(Icons.person_add_alt_1, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Invite to Workspace'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'invite_dm',
                    child: Row(
                      children: [
                        Icon(Icons.message, color: Colors.green),
                        SizedBox(width: 8),
                        Text('Invite to Direct Message'),
                      ],
                    ),
                  ),
                ],
          ),
          Padding(
            padding: const EdgeInsets.only(
              right: 12.0,
              left: 4.0,
              top: 4.0,
              bottom: 4.0,
            ),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Create'),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: _showCreateChannelDialog,
            ),
          ),
        ],
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 1),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
        ),
        child: ListView.builder(
          itemCount: _channels.length,
          itemBuilder: (context, index) {
            final channel = _channels[index];
            return ListTile(
              leading: Icon(
                channel['isPrivate'] == true ? Icons.lock_outline : Icons.tag,
              ),
              title: Text('#${channel['name']?.toString() ?? 'unknown'}'),
              subtitle: Text(
                channel['isPrivate'] == true
                    ? 'only allowed users can send, see, open'
                    : 'everyone can send, see, open',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => ChatScreen(
                          channelName: channel['name']?.toString() ?? 'Channel',
                        ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _channelNameController.dispose();
    super.dispose();
  }
}

// Chat Screen for individual channels
class ChatScreen extends StatefulWidget {
  final String channelName;
  final VoidCallback? deleteChannel;
  final Function(List<Map<String, String>>)? addMembersToChannel;
  final List<Map<String, String>>? userList;

  const ChatScreen({
    super.key,
    required this.channelName,
    this.deleteChannel,
    this.addMembersToChannel,
    this.userList,
  });

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.isNotEmpty) {
      setState(() {
        _messages.add({
          'text': _messageController.text,
          'sender': 'You',
          'time':
              '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
          'type': 'text',
        });
        _messageController.clear();
      });
      _scrollToBottom();

      // Send notification for message sent
      Provider.of<NotificationService>(context, listen: false).addNotification(
        AppNotification(
          title: 'Message Sent',
          body: 'You sent a message in #${widget.channelName}',
          timestamp: DateTime.now(),
        ),
      );
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _showAddMembersDialog() {
    if (widget.userList == null || widget.addMembersToChannel == null) return;

    showDialog(
      context: context,
      builder: (context) {
        List<bool> checked = List.generate(
          widget.userList!.length,
          (i) => false,
        );
        return StatefulBuilder(
          builder:
              (context, setState) => AlertDialog(
                title: const Text('Add Members'),
                content: SizedBox(
                  width: 300,
                  height: 300,
                  child: ListView.builder(
                    itemCount: widget.userList!.length,
                    itemBuilder: (context, index) {
                      final user = widget.userList![index];
                      return CheckboxListTile(
                        value: checked[index],
                        title: Text(user['name'] ?? 'Unknown'),
                        subtitle: Text(user['description'] ?? ''),
                        onChanged: (val) {
                          setState(() {
                            checked[index] = val ?? false;
                          });
                        },
                      );
                    },
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final selected = <Map<String, String>>[];
                      for (int i = 0; i < checked.length; i++) {
                        if (checked[i]) selected.add(widget.userList![i]);
                      }
                      if (widget.addMembersToChannel != null) {
                        widget.addMembersToChannel!(selected);
                      }
                      Navigator.pop(context);
                    },
                    child: const Text('Add'),
                  ),
                ],
              ),
        );
      },
    );
  }

  void _pickMedia() async {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library, color: Colors.green),
                  title: const Text('Photo Library'),
                  subtitle: const Text('Choose images from gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromGallery();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: Colors.blue),
                  title: const Text('Camera'),
                  subtitle: const Text('Take a photo'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromCamera();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.videocam, color: Colors.red),
                  title: const Text('Video'),
                  subtitle: const Text('Record or choose video'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickVideo();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.audiotrack, color: Colors.orange),
                  title: const Text('Audio'),
                  subtitle: const Text('Choose audio file'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickAudio();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.description, color: Colors.purple),
                  title: const Text('Document'),
                  subtitle: const Text('Choose document file'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickDocument();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.cancel, color: Colors.grey),
                  title: const Text('Cancel'),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
    );
  }

  void _pickImageFromGallery() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _addMediaMessage('image', pickedFile.path);
    }
  }

  void _pickImageFromCamera() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      _addMediaMessage('image', pickedFile.path);
    }
  }

  void _pickVideo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      _addMediaMessage('video', pickedFile.path);
    }
  }

  void _pickAudio() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
    );
    if (result != null) {
      _addMediaMessage('audio', result.files.single.path!);
    }
  }

  void _pickDocument() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'pdf',
        'doc',
        'docx',
        'txt',
        'ppt',
        'pptx',
        'xls',
        'xlsx',
      ],
    );
    if (result != null) {
      _addMediaMessage('document', result.files.single.path!);
    }
  }

  void _addMediaMessage(String type, String path) {
    setState(() {
      _messages.add({
        'text':
            type == 'image'
                ? '📷 Image'
                : type == 'video'
                ? '🎥 Video'
                : type == 'audio'
                ? '🎵 Audio'
                : type == 'document'
                ? '📄 Document'
                : 'Media',
        'type': type,
        'filePath': path,
        'sender': 'You',
        'time':
            '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
      });
    });
    _scrollToBottom();

    // Send notification for media sent
    Provider.of<NotificationService>(context, listen: false).addNotification(
      AppNotification(
        title: 'Media Sent',
        body: 'You sent a $type in #${widget.channelName}',
        timestamp: DateTime.now(),
      ),
    );
  }

  Widget _buildMessage(Map<String, String> message) {
    final isSender = message['sender'] == 'You';
    final messageType = message['type'] ?? 'text';
    final messageIndex = _messages.indexOf(message);

    return Align(
      alignment: isSender ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () => _showMessageOptions(messageIndex, isSender),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSender ? Colors.purple.shade100 : Colors.grey[200],
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(12),
              topRight: const Radius.circular(12),
              bottomLeft: Radius.circular(isSender ? 12 : 0),
              bottomRight: Radius.circular(isSender ? 0 : 12),
            ),
          ),
          child: Column(
            crossAxisAlignment:
                isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message['sender'] ?? '',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      color: isSender ? Colors.purple[800] : Colors.grey[800],
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    message['time'] ?? '',
                    style: GoogleFonts.poppins(
                      color: Colors.grey[600],
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              _buildMessageContent(message, messageType, isSender),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageContent(
    Map<String, String> message,
    String messageType,
    bool isSender,
  ) {
    final filePath = message['filePath'];

    switch (messageType) {
      case 'image':
        return _buildImageMessage(message, filePath, isSender);
      case 'video':
        return _buildVideoMessage(message, filePath, isSender);
      case 'audio':
        return _buildAudioMessage(message, filePath, isSender);
      case 'document':
        return _buildDocumentMessage(message, filePath, isSender);
      case 'deleted':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.block, size: 16, color: Colors.grey[500]),
            const SizedBox(width: 6),
            Text(
              message['text']!,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: Colors.grey[500],
              ),
            ),
          ],
        );
      default:
        return Text(
          message['text']!,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: isSender ? Colors.deepPurple[800] : Colors.grey[800],
          ),
        );
    }
  }

  Widget _buildImageMessage(
    Map<String, String> message,
    String? filePath,
    bool isSender,
  ) {
    if (filePath == null) return const Text('Image not available');

    return GestureDetector(
      onTap: () => _openImageViewer(filePath),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 200, maxHeight: 200),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(filePath),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 200,
                height: 150,
                color: Colors.grey[300],
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.broken_image, size: 50, color: Colors.grey),
                    Text('Image not found'),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildVideoMessage(
    Map<String, String> message,
    String? filePath,
    bool isSender,
  ) {
    if (filePath == null) return const Text('Video not available');

    return GestureDetector(
      onTap: () => _openVideoPlayer(filePath),
      child: Container(
        width: 200,
        height: 150,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.play_circle_filled, size: 60, color: Colors.white),
            Positioned(
              bottom: 8,
              left: 8,
              child: Row(
                children: [
                  Icon(Icons.videocam, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Video',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioMessage(
    Map<String, String> message,
    String? filePath,
    bool isSender,
  ) {
    if (filePath == null) return const Text('Audio not available');

    final fileName = filePath.split('/').last;

    return GestureDetector(
      onTap: () => _playAudio(filePath),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.audiotrack, color: Colors.orange[700], size: 24),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName.length > 20
                      ? '${fileName.substring(0, 20)}...'
                      : fileName,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    color: Colors.orange[800],
                  ),
                ),
                Text(
                  'Tap to play',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.orange[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentMessage(
    Map<String, String> message,
    String? filePath,
    bool isSender,
  ) {
    if (filePath == null) return const Text('Document not available');

    final fileName = filePath.split('/').last;
    final extension = fileName.split('.').last.toLowerCase();

    Color getDocumentColor() {
      switch (extension) {
        case 'pdf':
          return Colors.red;
        case 'doc':
        case 'docx':
          return Colors.blue;
        case 'xls':
        case 'xlsx':
          return Colors.green;
        case 'ppt':
        case 'pptx':
          return Colors.orange;
        default:
          return Colors.purple;
      }
    }

    return GestureDetector(
      onTap: () => _openDocument(filePath),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: getDocumentColor().withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: getDocumentColor().withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.description, color: getDocumentColor(), size: 24),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName.length > 20
                      ? '${fileName.substring(0, 20)}...'
                      : fileName,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    color: getDocumentColor(),
                  ),
                ),
                Text(
                  'Tap to open',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: getDocumentColor().withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Media viewer methods
  void _openImageViewer(String imagePath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageViewerScreen(imagePath: imagePath),
      ),
    );
  }

  void _openVideoPlayer(String videoPath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoPlayerScreen(videoPath: videoPath),
      ),
    );
  }

  void _playAudio(String audioPath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AudioPlayerScreen(audioPath: audioPath),
      ),
    );
  }

  void _openDocument(String documentPath) async {
    final result = await OpenFile.open(documentPath);
    if (result.type != ResultType.done) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open document: ${result.message}')),
      );
    }
  }

  void _showMessageOptions(int messageIndex, bool isSender) {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => SafeArea(
            child: Wrap(
              children: [
                if (isSender) ...[
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline,
                      color: Colors.orange,
                    ),
                    title: const Text('Delete for me'),
                    subtitle: const Text('Remove from this device only'),
                    onTap: () {
                      Navigator.pop(context);
                      _deleteMessageForMe(messageIndex);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete, color: Colors.red),
                    title: const Text('Delete for everyone'),
                    subtitle: const Text('Remove for all participants'),
                    onTap: () {
                      Navigator.pop(context);
                      _showDeleteForEveryoneConfirmation(messageIndex);
                    },
                  ),
                ] else ...[
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline,
                      color: Colors.orange,
                    ),
                    title: const Text('Delete for me'),
                    subtitle: const Text('Remove from this device only'),
                    onTap: () {
                      Navigator.pop(context);
                      _deleteMessageForMe(messageIndex);
                    },
                  ),
                ],
                ListTile(
                  leading: const Icon(Icons.copy, color: Colors.blue),
                  title: const Text('Copy message'),
                  onTap: () {
                    Navigator.pop(context);
                    _copyMessage(messageIndex);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.cancel, color: Colors.grey),
                  title: const Text('Cancel'),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
    );
  }

  void _showDeleteForEveryoneConfirmation(int messageIndex) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete for everyone?'),
            content: const Text(
              'This message will be deleted for all participants in this channel. This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _deleteMessageForEveryone(messageIndex);
                },
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  void _deleteMessageForMe(int messageIndex) {
    if (messageIndex >= 0 && messageIndex < _messages.length) {
      setState(() {
        _messages.removeAt(messageIndex);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Message deleted for you'),
          duration: Duration(seconds: 2),
        ),
      );

      // Send notification
      Provider.of<NotificationService>(context, listen: false).addNotification(
        AppNotification(
          title: 'Message Deleted',
          body: 'You deleted a message from #${widget.channelName}',
          timestamp: DateTime.now(),
        ),
      );
    }
  }

  void _deleteMessageForEveryone(int messageIndex) {
    if (messageIndex >= 0 && messageIndex < _messages.length) {
      final deletedMessage = _messages[messageIndex];

      setState(() {
        _messages[messageIndex] = {
          'text': 'This message was deleted',
          'sender': deletedMessage['sender']!,
          'time': deletedMessage['time']!,
          'type': 'deleted',
        };
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Message deleted for everyone'),
          duration: Duration(seconds: 2),
        ),
      );

      // Send notification
      Provider.of<NotificationService>(context, listen: false).addNotification(
        AppNotification(
          title: 'Message Deleted',
          body: 'You deleted a message for everyone in #${widget.channelName}',
          timestamp: DateTime.now(),
        ),
      );
    }
  }

  void _copyMessage(int messageIndex) async {
    if (messageIndex >= 0 && messageIndex < _messages.length) {
      final message = _messages[messageIndex];
      final messageText = message['text'] ?? '';

      // Copy to system clipboard
      await Clipboard.setData(ClipboardData(text: messageText));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Copied: "${messageText.length > 30 ? '${messageText.substring(0, 30)}...' : messageText}"',
          ),
          duration: const Duration(seconds: 2),
        ),
      );

      // Send notification
      Provider.of<NotificationService>(context, listen: false).addNotification(
        AppNotification(
          title: 'Message Copied',
          body: 'Message copied to clipboard',
          timestamp: DateTime.now(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple.shade300,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '# ${widget.channelName}',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              '${_messages.length} messages',
              style: GoogleFonts.poppins(fontSize: 12),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'delete') {
                if (widget.deleteChannel != null) {
                  widget.deleteChannel!();
                  Navigator.pop(context);
                }
              } else if (value == 'add') {
                _showAddMembersDialog();
              }
            },
            itemBuilder:
                (context) => [
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete Channel'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'add',
                    child: Row(
                      children: [
                        Icon(Icons.person_add, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Add Members'),
                      ],
                    ),
                  ),
                ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) => _buildMessage(_messages[index]),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _pickMedia,
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Message #${widget.channelName}',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
