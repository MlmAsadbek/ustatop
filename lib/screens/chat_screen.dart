import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema.dart';

/// Suhbat ekrani: xabarlar real vaqtda (realtime) yangilanadi.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.conversationId, required this.title});

  final String conversationId;
  final String title;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _client = Supabase.instance.client;
  final _matn = TextEditingController();
  late final Stream<List<Map<String, dynamic>>> _xabarlar = _client
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('conversation_id', widget.conversationId)
      .order('yuborilgan_vaqt');
  bool _yuborilmoqda = false;

  String? get _uid => _client.auth.currentUser?.id;

  @override
  void dispose() {
    _matn.dispose();
    super.dispose();
  }

  Future<void> _yuborish() async {
    final t = _matn.text.trim();
    final uid = _uid;
    if (t.isEmpty || uid == null) return;
    setState(() => _yuborilmoqda = true);
    try {
      await _client.from('messages').insert({
        'conversation_id': widget.conversationId,
        'yuboruvchi_user_id': uid,
        'matn': t,
      });
      _matn.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Yuborilmadi: $e")));
      }
    } finally {
      if (mounted) setState(() => _yuborilmoqda = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ranglarOf(context);
    final kenglik = MediaQuery.of(context).size.width * 0.75;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _xabarlar,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(child: Text("Xabarlarni yuklab bo'lmadi"));
                }
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final royxat = snap.data!.reversed.toList();
                if (royxat.isEmpty) {
                  return Center(child: Text('Suhbat boshlang', style: TextStyle(color: r.matnYumshoq)));
                }
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: royxat.length,
                  itemBuilder: (_, i) {
                    final x = royxat[i];
                    final men = x['yuboruvchi_user_id'] == _uid;
                    return Align(
                      alignment: men ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        constraints: BoxConstraints(maxWidth: kenglik),
                        decoration: BoxDecoration(
                          color: men ? r.ukk : r.karta,
                          borderRadius: BorderRadius.circular(14),
                          border: men ? null : Border.all(color: r.ajratgich),
                        ),
                        child: Text(
                          x['matn'] as String,
                          style: TextStyle(color: men ? Colors.white : r.matn),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _matn,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Xabar yozing',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _yuborilmoqda ? null : _yuborish,
                    icon: const Icon(Icons.send),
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
