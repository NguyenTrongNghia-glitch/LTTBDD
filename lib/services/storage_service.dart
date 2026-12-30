import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/contact.dart';

class StorageService {
  static const _cardKey = 'my_card', _contactsKey = 'contacts';

  static const defaultCard = Contact(
    name: 'Nguyễn Trọng Nghĩa',
    mssv: '0024418178',
    className: 'ĐHCNTT24A',
    phone: '0912345678',
    email: 'nghia.nt24@sinhvien.edu.vn',
  );

  Future<Contact> loadCard() async {
    final s = (await SharedPreferences.getInstance()).getString(_cardKey);
    return s == null ? defaultCard : Contact.fromJson(jsonDecode(s));
  }

  Future<void> saveCard(Contact c) async => (await SharedPreferences.getInstance())
      .setString(_cardKey, jsonEncode(c.toJson()));

  Future<List<Contact>> loadContacts() async {
    final s = (await SharedPreferences.getInstance()).getString(_contactsKey);
    if (s == null) return [];
    return (jsonDecode(s) as List).map((e) => Contact.fromJson(e)).toList();
  }

  Future<void> _write(List<Contact> list) async =>
      (await SharedPreferences.getInstance()).setString(
          _contactsKey, jsonEncode(list.map((c) => c.toJson()).toList()));

  Future<void> add(Contact c) async {
    final list = await loadContacts();
    list.removeWhere((e) => e.id == c.id);
    await _write([c, ...list]);
  }

  Future<void> remove(String id) async {
    final list = await loadContacts();
    list.removeWhere((e) => e.id == id);
    await _write(list);
  }
}
