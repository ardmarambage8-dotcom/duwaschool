import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_selector/file_selector.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:intl/intl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const DuwaSchoolApp());
}

class DuwaSchoolApp extends StatelessWidget {
  const DuwaSchoolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'පාසල් වැඩ',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final String parentPin = "1234"; // දෙමාපියන්ගේ PIN අංකය

  void _checkPinAndOpenUpload() {
    TextEditingController pinController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('දෙමාපියන් සඳහා පමණයි'),
        content: TextField(
          controller: pinController,
          keyboardType: TextInputType.number,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'PIN අංකය ඇතුළත් කරන්න',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('අවලංගු කරන්න'),
          ),
          ElevatedButton(
            onPressed: () {
              if (pinController.text == parentPin) {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const UploadWorkPage()),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN අංකය වැරදියි!')),
                );
              }
            },
            child: const Text('ඇතුළු වන්න'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('දුවගේ පාසල් වැඩ 📚', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: 'පවුලේ Chat 💬',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChatPage()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('lessons')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('දත්ත ලබාගැනීමේ දෝෂයක්!'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text('තවම පාඩම් කිසිවක් දමා නැත.', style: TextStyle(fontSize: 18, color: Colors.grey)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final subject = data['subject'] ?? 'විෂය';
              final note = data['note'] ?? '';
              final pdfBase64 = data['pdfBase64'] ?? '';
              final pdfName = data['pdfName'] ?? '';
              final date = data['date'] ?? '';

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.indigo.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              subject,
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
                            ),
                          ),
                          Text(date, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (note.isNotEmpty)
                        Text(note, style: const TextStyle(fontSize: 16, height: 1.4)),
                      if (pdfBase64.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () {
                            Uint8List pdfBytes = base64Decode(pdfBase64);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PdfViewerPage(title: subject, pdfBytes: pdfBytes),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              border: Border.all(color: Colors.red.shade200),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.picture_as_pdf, color: Colors.red, size: 30),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    pdfName.isNotEmpty ? pdfName : 'PDF පාඩම බලන්න ක්ලික් කරන්න',
                                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.red),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.red),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _checkPinAndOpenUpload,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('පාඩමක් දාන්න'),
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _msgController = TextEditingController();
  String _selectedSender = 'ගගනි'; // Default ලෙස ගගනි තෝරා ඇත

  final List> _members = [
    {'name': 'තාත්තා', 'icon': '👨', 'bgColor': Colors.blue.shade100, 'textColor': Colors.blue.shade900},
    {'name': 'අම්මා', 'icon': '👩', 'bgColor': Colors.pink.shade100, 'textColor': Colors.pink.shade900},
    {'name': 'ගගනි', 'icon': '👧', 'bgColor': Colors.purple.shade100, 'textColor': Colors.purple.shade900},
    {'name': 'තරු', 'icon': '🌟', 'bgColor': Colors.teal.shade100, 'textColor': Colors.teal.shade900},
  ];

  Map<String, dynamic> _getMemberStyle(String senderName) {
    return _members.firstWhere(
      (m) => m['name'] == senderName,
      orElse: () => {'name': senderName, 'icon': '💬', 'bgColor': Colors.grey.shade200, 'textColor': Colors.black87},
    );
  }

  Future<void> _sendMessage() async {
    String text = _msgController.text.trim();
    if (text.isEmpty) return;

    _msgController.clear();
    String timeStr = DateFormat('hh:mm a').format(DateTime.now());

    await FirebaseFirestore.instance.collection('chats').add({
      'sender': _selectedSender,
      'text': text,
      'time': timeStr,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  void _confirmDelete(String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('පණිවිඩය මකන්නද?'),
        content: const Text('මෙම පණිවිඩය සදහටම මැකී යනු ඇත.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('නැත'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(context);
              await FirebaseFirestore.instance.collection('chats').doc(docId).delete();
            },
            child: const Text('මකන්න'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('පවුලේ Chat 💬'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // 4 දෙනාගෙන් කෙනෙක් තෝරන තීරුව
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            color: Colors.indigo.shade50,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('මම: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(width: 4),
                  ..._members.map((member) {
                    final name = member['name'] as String;
                    final icon = member['icon'] as String;
                    final bgColor = member['bgColor'] as Color;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text('$name $icon', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        selected: _selectedSender == name,
                        selectedColor: bgColor,
                        onSelected: (val) {
                          if (val) setState(() => _selectedSender = name);
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // Chat Messages පෙන්වන කොටස
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('පණිවිඩ ලබාගැනීමේ දෝෂයක්!'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'තවම පණිවිඩ කිසිවක් නැත.\nපහළින් පණිවිඩයක් යවන්න!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final sender = data['sender'] ?? 'ගගනි';
                    final text = data['text'] ?? '';
                    final time = data['time'] ?? '';
                    final isMe = sender == _selectedSender;
                    final style = _getMemberStyle(sender);

                    return GestureDetector(
                      onLongPress: () => _confirmDelete(doc.id),
                      child: Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                          decoration: BoxDecoration(
                            color: style['bgColor'] as Color,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(14),
                              topRight: const Radius.circular(14),
                              bottomLeft: Radius.circular(isMe ? 14 : 0),
                              bottomRight: Radius.circular(isMe ? 0 : 14),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${style['name']} ${style['icon']}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: style['textColor'] as Color,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(text, style: const TextStyle(fontSize: 16)),
                              const SizedBox(height: 4),
                              Text(time, style: const TextStyle(fontSize: 10, color: Colors.black54)),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // පණිවිඩ ලියන කොටස
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 4)],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: '$_selectedSender ලෙස පණිවිඩයක් ලියන්න...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: Colors.indigo,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UploadWorkPage extends StatefulWidget {
  const UploadWorkPage({super.key});

  @override
  State<UploadWorkPage> createState() => _UploadWorkPageState();
}

class _UploadWorkPageState extends State<UploadWorkPage> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  Uint8List? _pdfBytes;
  String _pdfName = '';
  bool _isUploading = false;

  Future<void> _pickPdf() async {
    const XTypeGroup pdfGroup = XTypeGroup(
      label: 'PDFs',
      extensions: <String>['pdf'],
    );
    final XFile? file = await openFile(acceptedTypeGroups: <XTypeGroup>[pdfGroup]);

    if (file != null) {
      Uint8List bytes = await file.readAsBytes();
      if (bytes.length > 720 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PDF එක 700KB ට වඩා වැඩියි! කරුණාකර කුඩා PDF එකක් තෝරන්න.')),
          );
        }
        return;
      }

      setState(() {
        _pdfBytes = bytes;
        _pdfName = file.name;
      });
    }
  }

  Future<void> _uploadLesson() async {
    if (_subjectController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('කරුණාකර විෂය හෝ මාතෘකාව ඇතුළත් කරන්න')),
      );
      return;
    }

    if (_noteController.text.trim().isEmpty && _pdfBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('කරුණාකර පණිවිඩයක් ලියන්න හෝ PDF එකක් තෝරන්න')),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      String pdfBase64 = '';

      if (_pdfBytes != null) {
        pdfBase64 = base64Encode(_pdfBytes!);
      }

      String formattedDate = DateFormat('yyyy-MM-dd  hh:mm a').format(DateTime.now());
      await FirebaseFirestore.instance.collection('lessons').add({
        'subject': _subjectController.text.trim(),
        'note': _noteController.text.trim(),
        'pdfBase64': pdfBase64,
        'pdfName': _pdfName,
        'date': formattedDate,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('සාර්ථකව දුවගේ App එකට යැව්වා!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('දෝෂයක්: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('අලුත් පාඩමක් එකතු කරන්න'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _subjectController,
                decoration: const InputDecoration(
                  labelText: 'විෂය (උදා: ගණිතය, විද්‍යාව, සිංහල)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _noteController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'WhatsApp පණිවිඩය මෙතන Paste කරන්න (අවශ්‍ය නම්)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickPdf,
                icon: const Icon(Icons.attach_file),
                label: Text(_pdfName.isEmpty ? 'PDF ගොනුවක් තෝරන්න (700KB දක්වා)' : 'තෝරාගත් PDF: $_pdfName'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isUploading ? null : _uploadLesson,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isUploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('දුවගේ Phone එකට යවන්න', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PdfViewerPage extends StatelessWidget {
  final String title;
  final Uint8List pdfBytes;

  const PdfViewerPage({super.key, required this.title, required this.pdfBytes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SfPdfViewer.memory(pdfBytes),
    );
  }
}
