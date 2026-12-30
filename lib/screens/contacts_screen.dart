import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'contact_detail_screen.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  List<Contact> _all = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await StorageService().loadContacts();
    if (mounted) setState(() => _all = list);
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final list = _all
        .where((c) => c.name.toLowerCase().contains(q) || c.mssv.contains(q))
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search), hintText: 'Tìm theo tên hoặc MSSV'),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('Chưa có liên hệ phù hợp'))
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final c = list[i];
                    return ListTile(
                      leading: Hero(
                        tag: c.id,
                        child: CircleAvatar(
                          backgroundColor: gold,
                          foregroundColor: navy,
                          child: Text(initials(c.name)),
                        ),
                      ),
                      title: Text(c.name),
                      subtitle: Text('${c.mssv}  ${c.className}'),
                      onTap: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ContactDetailScreen(contact: c)));
                        _load();
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
