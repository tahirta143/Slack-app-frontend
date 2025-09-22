import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:just_audio/just_audio.dart';
import 'package:open_file/open_file.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import '../notification/notification.dart';

class Chat extends StatefulWidget {
  const Chat({super.key});

  @override
  _ChatState createState() => _ChatState();
}

class _ChatState extends State<Chat> {
  final List<Map<String, dynamic>> _directMessages = [
    {
      'name': 'John Doe',
      'lastMessage': 'Hey, how are you doing?',
      'time': '2:30 PM',
      'unreadCount': 2,
      'isOnline': true,
    },
    {
      'name': 'Jane Smith',
      'lastMessage': 'Thanks for the help!',
      'time': '1:15 PM',
      'unreadCount': 0,
      'isOnline': false,
    },
    {
      'name': 'Bob Johnson',
      'lastMessage': 'Let\'s schedule a meeting',
      'time': '12:45 PM',
      'unreadCount': 1,
      'isOnline': true,
    },
    {
      'name': 'Alice Wilson',
      'lastMessage': 'Great work on the project!',
      'time': 'Yesterday',
      'unreadCount': 0,
      'isOnline': false,
    },
  ];

  void _showInviteDialog() {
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
          'Direct Messages',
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
          Padding(
            padding: const EdgeInsets.only(
              right: 12.0,
              left: 4.0,
              top: 4.0,
              bottom: 4.0,
            ),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.person_add, size: 18),
              label: const Text('Invite'),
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
              onPressed: _showInviteDialog,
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
          itemCount: _directMessages.length,
          itemBuilder: (context, index) {
            final dm = _directMessages[index];
            return ListTile(
              leading: Stack(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.purple.shade100,
                    child: Text(
                      dm['name'][0].toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: Colors.purple.shade700,
                      ),
                    ),
                  ),
                  if (dm['isOnline'])
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              title: Text(
                dm['name'],
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              subtitle: Text(
                dm['lastMessage'],
                style: GoogleFonts.poppins(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    dm['time'],
                    style: GoogleFonts.poppins(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                  if (dm['unreadCount'] > 0)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${dm['unreadCount']}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => IndividualChatScreen(
                          userName: dm['name'],
                          isOnline: dm['isOnline'],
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
}

// Individual Chat Screen for direct messages
class IndividualChatScreen extends StatefulWidget {
  final String userName;
  final bool isOnline;

  const IndividualChatScreen({
    super.key,
    required this.userName,
    required this.isOnline,
  });

  @override
  _IndividualChatScreenState createState() => _IndividualChatScreenState();
}

class _IndividualChatScreenState extends State<IndividualChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Initialize messages with sample conversation
    _messages.addAll([
      {
        'text': 'Hey there! How are you doing?',
        'sender': widget.userName,
        'time': '2:25 PM',
        'type': 'text',
      },
      {
        'text': 'I\'m doing great, thanks for asking!',
        'sender': 'You',
        'time': '2:26 PM',
        'type': 'text',
      },
      {
        'text': 'Are we still on for the meeting tomorrow?',
        'sender': widget.userName,
        'time': '2:30 PM',
        'type': 'text',
      },
    ]);
  }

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

      // Send notification for direct message sent
      Provider.of<NotificationService>(context, listen: false).addNotification(
        AppNotification(
          title: 'Direct Message Sent',
          body: 'You sent a message to ${widget.userName}',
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

  void _showDeleteChatDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Chat'),
            content: Text(
              'Are you sure you want to delete this chat with ${widget.userName}? This action cannot be undone.',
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
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Go back to chat list
                  Provider.of<NotificationService>(
                    context,
                    listen: false,
                  ).addNotification(
                    AppNotification(
                      title: 'Chat Deleted',
                      body: 'Chat with ${widget.userName} has been deleted',
                      timestamp: DateTime.now(),
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Chat with ${widget.userName} deleted'),
                    ),
                  );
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

  void _pickMedia() {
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
                  onTap: () async {
                    Navigator.pop(context);
                    await _pickImage();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: Colors.blue),
                  title: const Text('Camera'),
                  subtitle: const Text('Take a photo with camera'),
                  onTap: () async {
                    Navigator.pop(context);
                    await _pickImageFromCamera();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.videocam, color: Colors.red),
                  title: const Text('Video'),
                  subtitle: const Text('Record or choose video'),
                  onTap: () async {
                    Navigator.pop(context);
                    await _pickVideo();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.audiotrack, color: Colors.orange),
                  title: const Text('Audio'),
                  subtitle: const Text('Choose audio file'),
                  onTap: () async {
                    Navigator.pop(context);
                    await _pickAudio();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.description, color: Colors.purple),
                  title: const Text('Document'),
                  subtitle: const Text('Choose document file'),
                  onTap: () async {
                    Navigator.pop(context);
                    await _pickDocument();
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

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      _addMediaMessage('image', image.name, image.path);
    }
  }

  Future<void> _pickImageFromCamera() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      _addMediaMessage('image', image.name, image.path);
    }
  }

  Future<void> _pickVideo() async {
    final ImagePicker picker = ImagePicker();
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);

    if (video != null) {
      _addMediaMessage('video', video.name, video.path);
    }
  }

  Future<void> _pickAudio() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
    );

    if (result != null && result.files.single.path != null) {
      final file = result.files.first;
      _addMediaMessage('audio', file.name, file.path!);
    }
  }

  Future<void> _pickDocument() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'xlsx', 'pptx'],
    );

    if (result != null && result.files.single.path != null) {
      final file = result.files.first;
      _addMediaMessage('document', file.name, file.path!);
    }
  }

  void _addMediaMessage(String type, String fileName, String filePath) {
    setState(() {
      _messages.add({
        'text': fileName,
        'sender': 'You',
        'time':
            '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
        'type': type,
        'filePath': filePath,
      });
    });
    _scrollToBottom();

    // Send notification for media sent
    Provider.of<NotificationService>(context, listen: false).addNotification(
      AppNotification(
        title: 'Media Sent',
        body: 'You sent a $type to ${widget.userName}',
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
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSender ? Colors.deepPurple[100] : Colors.grey[200],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment:
                isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message['sender']!,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color:
                          isSender ? Colors.deepPurple[800] : Colors.grey[800],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    message['time']!,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.grey[600],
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
    return Column(
      crossAxisAlignment:
          isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (filePath != null)
          GestureDetector(
            onTap: () => _openImageViewer(filePath),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 200, maxHeight: 200),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(filePath),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 200,
                      height: 100,
                      color: Colors.grey[200],
                      child: const Icon(Icons.broken_image, size: 50),
                    );
                  },
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.image, color: Colors.blue, size: 16),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                message['text']!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isSender ? Colors.deepPurple[600] : Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVideoMessage(
    Map<String, String> message,
    String? filePath,
    bool isSender,
  ) {
    return Column(
      crossAxisAlignment:
          isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => filePath != null ? _openVideoPlayer(filePath) : null,
          child: Container(
            width: 200,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.play_circle_outline, color: Colors.white, size: 50),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'VIDEO',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.videocam, color: Colors.red, size: 16),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                message['text']!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isSender ? Colors.deepPurple[600] : Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAudioMessage(
    Map<String, String> message,
    String? filePath,
    bool isSender,
  ) {
    return GestureDetector(
      onTap: () => filePath != null ? _playAudio(filePath) : null,
      child: Container(
        width: 250,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSender ? Colors.deepPurple[50] : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message['text']!,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color:
                          isSender ? Colors.deepPurple[800] : Colors.grey[800],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.audiotrack, color: Colors.green, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Audio file',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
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

  Widget _buildDocumentMessage(
    Map<String, String> message,
    String? filePath,
    bool isSender,
  ) {
    final fileName = message['text']!;
    final extension = fileName.split('.').last.toUpperCase();

    return GestureDetector(
      onTap: () => filePath != null ? _openDocument(filePath) : null,
      child: Container(
        width: 250,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSender ? Colors.deepPurple[50] : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getDocumentColor(extension),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  extension.length > 3 ? extension.substring(0, 3) : extension,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color:
                          isSender ? Colors.deepPurple[800] : Colors.grey[800],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.insert_drive_file,
                        color: Colors.orange,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$extension Document',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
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

  Color _getDocumentColor(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return Colors.red;
      case 'doc':
      case 'docx':
        return Colors.blue;
      case 'xlsx':
      case 'xls':
        return Colors.green;
      case 'pptx':
      case 'ppt':
        return Colors.orange;
      case 'txt':
        return Colors.grey;
      default:
        return Colors.purple;
    }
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
              'This message will be deleted for all participants in this chat. This action cannot be undone.',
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
          body: 'You deleted a message from this chat',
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
          body: 'You deleted a message for everyone',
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
        title: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.purple.shade100,
                  child: Text(
                    widget.userName[0].toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      color: Colors.purple.shade700,
                    ),
                  ),
                ),
                if (widget.isOnline)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.userName,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  widget.isOnline ? 'Online' : 'Offline',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color:
                        widget.isOnline ? Colors.green[100] : Colors.grey[300],
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'delete') {
                _showDeleteChatDialog();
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
                        Text('Delete Chat'),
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
                      hintText: 'Message ${widget.userName}',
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

// Image Viewer Screen
class ImageViewerScreen extends StatelessWidget {
  final String imagePath;

  const ImageViewerScreen({Key? key, required this.imagePath})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Image Viewer',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          child: Image.file(
            File(imagePath),
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.broken_image,
                    size: 100,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Could not load image',
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// Video Player Screen
class VideoPlayerScreen extends StatefulWidget {
  final String videoPath;

  const VideoPlayerScreen({Key? key, required this.videoPath})
    : super(key: key);

  @override
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  void _initializeVideo() async {
    _controller = VideoPlayerController.file(File(widget.videoPath));
    try {
      await _controller.initialize();
      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      print('Error initializing video: $e');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Video Player',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ),
      body: Center(
        child:
            _isInitialized
                ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _controller.value.isPlaying
                                  ? _controller.pause()
                                  : _controller.play();
                            });
                          },
                          icon: Icon(
                            _controller.value.isPlaying
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_filled,
                            color: Colors.white,
                            size: 50,
                          ),
                        ),
                      ],
                    ),
                  ],
                )
                : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 16),
                    Text(
                      'Loading video...',
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                  ],
                ),
      ),
    );
  }
}

// Audio Player Screen
class AudioPlayerScreen extends StatefulWidget {
  final String audioPath;

  const AudioPlayerScreen({Key? key, required this.audioPath})
    : super(key: key);

  @override
  _AudioPlayerScreenState createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  bool _isLoading = true;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _initializeAudio();
  }

  void _initializeAudio() async {
    try {
      await _audioPlayer.setFilePath(widget.audioPath);
      _audioPlayer.durationStream.listen((duration) {
        setState(() {
          _duration = duration ?? Duration.zero;
          _isLoading = false;
        });
      });
      _audioPlayer.positionStream.listen((position) {
        setState(() {
          _position = position;
        });
      });
      _audioPlayer.playerStateStream.listen((state) {
        setState(() {
          _isPlaying = state.playing;
        });
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error loading audio: $e');
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple[900],
      appBar: AppBar(
        backgroundColor: Colors.deepPurple[800],
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Audio Player',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ),
      body: Center(
        child:
            _isLoading
                ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 16),
                    Text(
                      'Loading audio...',
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                  ],
                )
                : Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.deepPurple[700],
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: const Icon(
                          Icons.music_note,
                          size: 80,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        widget.audioPath.split('/').last,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      Slider(
                        value: _position.inSeconds.toDouble(),
                        max: _duration.inSeconds.toDouble(),
                        onChanged: (value) {
                          _audioPlayer.seek(Duration(seconds: value.toInt()));
                        },
                        activeColor: Colors.white,
                        inactiveColor: Colors.white30,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDuration(_position),
                            style: GoogleFonts.poppins(color: Colors.white),
                          ),
                          Text(
                            _formatDuration(_duration),
                            style: GoogleFonts.poppins(color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () {
                              _audioPlayer.seek(
                                _position - const Duration(seconds: 10),
                              );
                            },
                            icon: const Icon(
                              Icons.replay_10,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          const SizedBox(width: 20),
                          IconButton(
                            onPressed: () {
                              _isPlaying
                                  ? _audioPlayer.pause()
                                  : _audioPlayer.play();
                            },
                            icon: Icon(
                              _isPlaying
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_filled,
                              color: Colors.white,
                              size: 60,
                            ),
                          ),
                          const SizedBox(width: 20),
                          IconButton(
                            onPressed: () {
                              _audioPlayer.seek(
                                _position + const Duration(seconds: 10),
                              );
                            },
                            icon: const Icon(
                              Icons.forward_10,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
      ),
    );
  }
}
