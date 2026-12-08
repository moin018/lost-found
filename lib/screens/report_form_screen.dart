import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_user.dart';
import '../models/item_report.dart';
import '../services/storage.dart';
import '../services/validators.dart';
import '../theme.dart';
import '../widgets/item_photo.dart';

/// Epic 2 - lost (2.1) and found (2.2) report form, plus contact info (4.1.1).
class ReportFormScreen extends StatefulWidget {
  final String type; // 'lost' or 'found'
  final AppUser user;
  const ReportFormScreen({super.key, required this.type, required this.user});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _location = TextEditingController();
  late final TextEditingController _contact =
      TextEditingController(text: widget.user.email);
  String _category = kCategories.first;
  DateTime _date = DateTime.now();
  String? _photo;
  bool _busy = false;

  bool get _isLost => widget.type == 'lost';
  Color get _color => _isLost ? AppColors.lost : AppColors.found;

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _location.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final x = await ImagePicker()
          .pickImage(source: source, maxWidth: 800, imageQuality: 70);
      if (x == null) return;
      final bytes = await x.readAsBytes();
      setState(() => _photo = base64Encode(bytes));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not load the photo')));
      }
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await Storage.addItem(ItemReport(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: widget.type,
      name: _name.text.trim(),
      description: _desc.text.trim(),
      category: _category,
      date: _date,
      location: _location.text.trim(),
      photoBase64: _photo,
      ownerId: widget.user.id,
      ownerName: widget.user.name,
      createdAt: DateTime.now(),
      contact: _contact.text.trim(),
    ));
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Storage is full. Try removing the photo.')));
    }
  }

  Widget _section(String title, IconData icon, List<Widget> children) =>
      Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: _color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 18, color: _color),
            ),
            const SizedBox(width: 10),
            Text(title,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink)),
          ]),
          const SizedBox(height: 16),
          ...children,
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLost ? 'Report lost item' : 'Report found item',
            style: const TextStyle(fontWeight: FontWeight.w800)),
        flexibleSpace: Container(
          decoration: BoxDecoration(
              gradient:
                  _isLost ? AppColors.lostGradient : AppColors.foundGradient),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _form,
              child: Column(children: [
                _section('Item details', Icons.inventory_2_outlined, [
                  TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                        labelText: _isLost ? 'Item name' : 'Found item name',
                        hintText: 'e.g. Black leather wallet'),
                    validator: (v) => Validators.required(v, 'Item name'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _desc,
                    maxLines: 4,
                    decoration: const InputDecoration(
                        labelText: 'Description',
                        alignLabelWithHint: true,
                        hintText: 'Color, brand, marks, contents...'),
                    validator: (v) => Validators.required(v, 'Description'),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _category,
                    decoration:
                        const InputDecoration(labelText: 'Category'),
                    items: kCategories
                        .map((c) =>
                            DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _category = v ?? _category),
                  ),
                ]),
                _section('When & where', Icons.place_outlined, [
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(14),
                    child: InputDecorator(
                      decoration: InputDecoration(
                          labelText: _isLost ? 'Date lost' : 'Date found',
                          prefixIcon: const Icon(Icons.event_outlined),
                          suffixIcon:
                              const Icon(Icons.arrow_drop_down_rounded)),
                      child: Text(formatDate(_date)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _location,
                    decoration: InputDecoration(
                        labelText: _isLost
                            ? 'Where did you lose it?'
                            : 'Where did you find it?',
                        prefixIcon: const Icon(Icons.place_outlined)),
                    validator: (v) => Validators.required(v, 'Location'),
                  ),
                ]),
                _section('Photo (optional)', Icons.photo_camera_outlined, [
                  if (_photo != null) ...[
                    Stack(children: [
                      ItemPhoto(
                          base64: _photo,
                          width: double.infinity,
                          height: 200,
                          isLost: _isLost),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.black54,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.close_rounded,
                                color: Colors.white, size: 18),
                            onPressed: () => setState(() => _photo = null),
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                  ],
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(_photo == null
                            ? (kIsWeb ? 'Choose photo' : 'Gallery')
                            : 'Change photo'),
                      ),
                    ),
                    if (!kIsWeb) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickPhoto(ImageSource.camera),
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('Camera'),
                        ),
                      ),
                    ],
                  ]),
                ]),
                _section('Contact information', Icons.contact_phone_outlined, [
                  TextFormField(
                    controller: _contact,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email or phone number',
                      helperText:
                          'Shown on the report so people can reach you',
                      prefixIcon: Icon(Icons.alternate_email_rounded),
                    ),
                    validator: Validators.contact,
                  ),
                ]),
                const SizedBox(height: 4),
                Container(
                  decoration: BoxDecoration(
                    gradient: _isLost
                        ? AppColors.lostGradient
                        : AppColors.foundGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent),
                    onPressed: _busy ? null : _save,
                    child: _busy
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5, color: Colors.white))
                        : Text(_isLost
                            ? 'Submit lost report'
                            : 'Submit found report'),
                  ),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
