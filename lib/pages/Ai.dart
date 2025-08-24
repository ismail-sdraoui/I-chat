import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:photo_view/photo_view.dart';

const String _apiKey = 'AIzaSyDyagy-AFnzcyIAAFYiHLB5Osp4a88e5Sk';

void main() {
  runApp(const GenerativeAISample());
}

class GenerativeAISample extends StatelessWidget {
  const GenerativeAISample({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ichat',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: const Color.fromARGB(255, 171, 222, 244),
        ),
        useMaterial3: true,
      ),
      home: ChatScreen(title: 'Ichat'),
    );
  }
}

class ChatScreen extends StatefulWidget {
  ChatScreen({Key? key, required this.title}) : super(key: key);

  final String title;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<({Image? image, String? text, bool fromUser})> _generatedContent =
      <({Image? image, String? text, bool fromUser})>[];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onBackground,
                borderRadius: BorderRadius.circular(15.0),
              ),
              child: IconButton(
                icon: Icon(Icons.add),
                onPressed: () {
                  clearMessages(); // Clear messages when add icon is pressed
                },
              ),
            ),
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            Navigator.pop(context); // Navigate back to the previous screen
          },
        ),
        title: Text(widget.title),
        centerTitle: true,
      ),
      backgroundColor: Theme.of(context).colorScheme.onPrimary,
      body: const ChatWidget(apiKey: _apiKey),
    );
  }

  void clearMessages() {
    setState(() {
      _generatedContent.clear();
    });
  }
}

class ChatWidget extends StatefulWidget {
  const ChatWidget({
    required this.apiKey,
    Key? key,
  }) : super(key: key);

  final String apiKey;

  @override
  State<ChatWidget> createState() => _ChatWidgetState();
}

class _ChatWidgetState extends State<ChatWidget> {
  Uint8List? _imagePreview;

  late final GenerativeModel _model;
  late final GenerativeModel _visionModel;
  late final ChatSession _chat;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();
  final FocusNode _textFieldFocus = FocusNode();
  final List<({Image? image, String? text, bool fromUser})> _generatedContent =
      <({Image? image, String? text, bool fromUser})>[];
  bool _loading = false;
  void clearMessages() {
    setState(() {
      _generatedContent.clear();
    });
  }

  @override
  void initState() {
    super.initState();
    _model = GenerativeModel(
      model: 'gemini-1.5-flash-latest',
      apiKey: widget.apiKey,
    );
    _visionModel = GenerativeModel(
      model: 'gemini-pro-vision',
      apiKey: widget.apiKey,
    );
    _chat = _model.startChat();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 750),
        curve: Curves.easeOutCirc,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textFieldDecoration = InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      hintText: 'write a message...',
      fillColor: Theme.of(context).colorScheme.tertiary,
      filled: true,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(25),
        ),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(25),
        ),
        borderSide: BorderSide.none,
      ),
      suffixIcon: Padding(
        padding: const EdgeInsets.only(right: 5.0),
        child: IconButton(
          onPressed: !_loading
              ? () async {
                  _selectAndSendImage();
                }
              : null,
          icon: Image.network(
            'lib/assets/images/image.png',
            height: 25,
            width: 25,
            color: Theme.of(context).colorScheme.inversePrimary,
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _apiKey.isNotEmpty
                ? ListView.builder(
                    controller: _scrollController,
                    itemBuilder: (context, idx) {
                      final content = _generatedContent[idx];
                      return MessageWidget(
                        text: content.text,
                        image: content.image,
                        isFromUser: content.fromUser,
                        aiName: content.fromUser ? null : 'Gemini',
                        aiImage: content.fromUser
                            ? null
                            : Center(
                                child: Image.asset('lib/images/AIgemini.png')),
                      );
                    },
                    itemCount: _generatedContent.length,
                  )
                : ListView(
                    children: const [
                      Text(
                        'No API key found. Please provide an API Key using '
                        "'--dart-define' to set the 'API_KEY' declaration.",
                      ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
            child: Column(
              children: [
                if (_imagePreview != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    width: 70, // Change the width here
                    height: 70, // Change the height here
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(10),
                      color: Theme.of(context)
                          .colorScheme
                          .tertiary, // Set background color
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        _imagePreview!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        autofocus: true,
                        focusNode: _textFieldFocus,
                        decoration: textFieldDecoration,
                        controller: _textController,
                        onSubmitted: (message) {
                          _sendChatMessage(message);
                        },
                      ),
                    ),
                    if (!_loading)
                      IconButton(
                        onPressed: () async {
                          if (_imagePreview != null) {
                            _sendImagePrompt(
                              _textController.text,
                              _imagePreview!,
                            );
                          } else {
                            _sendChatMessage(_textController.text);
                          }
                          _scrollDown();
                        },
                        icon: Icon(
                          Icons.send_rounded,
                          color: Theme.of(context).colorScheme.inversePrimary,
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: LoadingAnimationWidget.waveDots(
                          color: Theme.of(context).colorScheme.inversePrimary,
                          size: 25,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  void _selectAndSendImage() async {
    // Check if there's already a previewed image
    if (_imagePreview != null) {
      // Remove the previewed image if tapped
      setState(() {
        _imagePreview = null;
      });
      return; // Exit the method
    }

    // If there's no previewed image, select a new one
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedImage != null) {
      final imageBytes = await pickedImage.readAsBytes();
      setState(() {
        _imagePreview = imageBytes;
      });
    }
  }

  Future<void> _sendChatMessage(String message) async {
    if (message.trim().isEmpty) {
      return;
    }
    setState(() {
      _loading = true;
    });

    try {
      _generatedContent.add((image: null, text: message, fromUser: true));
      final response = await _chat.sendMessage(Content.text(message));
      final text = response.text;
      _generatedContent.add((image: null, text: text, fromUser: false));

      if (text == null) {
        _showError('No response from API.');
      } else {
        _scrollDown();
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() {
        _loading = false;
        _imagePreview = null; // Clear the image preview after sending
      });
      _textController.clear();
      _textFieldFocus.requestFocus();
    }
  }

  Future<void> _sendImagePrompt(String message, Uint8List imageBytes) async {
    setState(() {
      _loading = true;
    });

    try {
      final content = [
        Content.multi([
          if (message.isNotEmpty) TextPart(message),
          DataPart('image/jpeg', imageBytes),
        ])
      ];

      // Add the user's message with image if the message is not empty
      if (message.isNotEmpty) {
        setState(() {
          _generatedContent.add(
              (image: Image.memory(imageBytes), text: message, fromUser: true));
        });
      }

      // Send the image and message to the AI
      final response = await _visionModel.generateContent(content);
      final text = response.text;

      // Add the AI's response
      setState(() {
        _generatedContent.add((image: null, text: text, fromUser: false));
      });

      if (text == null) {
        _showError('No response from API.');
      } else {
        _scrollDown();
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() {
        _loading = false;
        _imagePreview = null; // Clear the image preview after sending
      });
      _textController.clear();
      _textFieldFocus.requestFocus();
    }
  }

  void _showError(String message) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Something went wrong'),
          content: SingleChildScrollView(
            child: SelectableText(message),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            )
          ],
        );
      },
    );
  }
}

class MessageWidget extends StatelessWidget {
  const MessageWidget({
    Key? key,
    this.image,
    this.text,
    required this.isFromUser,
    this.aiName,
    this.aiImage,
  }) : super(key: key);

  final Image? image;
  final String? text;
  final bool isFromUser;
  final String? aiName;
  final Widget? aiImage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor =
        isFromUser ? Colors.deepPurple : theme.colorScheme.inversePrimary;
    final textColor = isFromUser ? Colors.white : theme.colorScheme.tertiary;
    final margin = isFromUser
        ? const EdgeInsets.only(
            bottom: 10, left: 50) // Adjust the left margin for user's messages
        : const EdgeInsets.only(
            bottom: 10, right: 50); // Adjust the right margin for AI's messages

    return GestureDetector(
      onLongPress: () {
        _showMessageOptions(context, text, isFromUser);
      },
      child: Column(
        crossAxisAlignment:
            isFromUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (!isFromUser && aiName != null && aiImage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 1),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17, // Adjusted radius
                    backgroundColor: const Color.fromARGB(255, 43, 34, 34),
                    child: ClipOval(
                      child: aiImage!,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 10), // Adjusted padding
                    child: Text(
                      aiName!,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            mainAxisAlignment:
                isFromUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 520),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 17,
                  ),
                  margin: margin,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (text != null)
                        MarkdownBody(
                          data: text!,
                          styleSheet: MarkdownStyleSheet(
                            p: TextStyle(color: textColor),
                          ),
                        ),
                      if (!isFromUser && text != null)
                        Align(
                          alignment: Alignment.bottomRight,
                          child: IconButton(
                            icon: Icon(
                              Icons.copy,
                              size: 18,
                              color: textColor.withOpacity(1),
                            ),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: text!));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Copied to clipboard'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (image != null) // Add this condition to display the image
            Padding(
              padding: EdgeInsets.only(
                  left: isFromUser ? 0 : 10,
                  right: isFromUser
                      ? 10
                      : 0), // Adjust the padding based on message direction
              child: Container(
                constraints: BoxConstraints(
                    maxWidth:
                        200), // Adjust the max width of the image container
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: GestureDetector(
                    onTap: () {
                      if (image != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FullScreenImage(
                              imageProvider: image!.image,
                            ),
                          ),
                        );
                      }
                    },
                    child: image,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showMessageOptions(
      BuildContext context, String? text, bool isFromUser) {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(Offset.zero);

    final messageOptions = const <PopupMenuEntry>[
      PopupMenuItem(
        value: 'copy',
        child: Text('Copy'),
      ),
    ];

    final position = isFromUser
        ? RelativeRect.fromLTRB(offset.dx, offset.dy, 0, 0)
        : RelativeRect.fromLTRB(offset.dx, offset.dy, renderBox.size.width, 0);

    showMenu(
      context: context,
      position: position,
      items: messageOptions,
    ).then((value) {
      if (value == 'copy' && text != null) {
        Clipboard.setData(ClipboardData(text: text));
      }
    });
  }
}

class FullScreenImage extends StatelessWidget {
  final ImageProvider imageProvider;

  const FullScreenImage({Key? key, required this.imageProvider})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_outlined),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      backgroundColor: Colors.black,
      body: Center(
        child: PhotoView(
          imageProvider: imageProvider, // Display the full image
          minScale: PhotoViewComputedScale.contained,
          maxScale: PhotoViewComputedScale.covered * 2.0,
        ),
      ),
    );
  }
}
