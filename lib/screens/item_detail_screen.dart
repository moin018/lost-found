import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/app_user.dart';
import '../models/item_report.dart';
import '../services/storage.dart';
import '../theme.dart';
import '../widgets/item_photo.dart';

/// Task 2.3 View Item Details + Epic 4 (contact the reporter, mark resolved).
class ItemDetailScreen extends StatefulWidget {
  final ItemReport item;
  final AppUser user;
  const ItemDetailScreen({super.key, required this.item, required this.user});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late ItemReport _item = widget.item;

  bool get _isOwner => _item.ownerId == widget.user.id;
  bool get _contactIsEmail => _item.contact.contains('@');

  void _snack(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _item.contact));
    _snack('Contact copied to clipboard');
  }

  /// Task 4.1.3 - contact option (opens email/phone app, falls back to copy).
  Future<void> _contactReporter() async {
    final uri = _contactIsEmail
        ? Uri(
            scheme: 'mailto',
            path: _item.contact,
            query: _encodeQuery({
              'subject':
                  '${_item.isLost ? 'Lost' : 'Found'} item: ${_item.name}',
              'body':
                  'Hi ${_item.ownerName},\n\nI am contacting you about your report "${_item.name}".\n',
            }))
        : Uri(scheme: 'tel', path: _item.contact);
    var opened = false;
    try {
      opened = await launchUrl(uri);
    } catch (_) {}
    if (!opened) {
      await _copy();
      _snack('Could not open an app, contact copied instead');
    }
  }

  String _encodeQuery(Map<String, String> p) => p.entries
      .map((e) =>
          '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
      .join('&');

  /// Task 4.2.2 / 4.2.3 / 4.2.4
  Future<void> _resolve() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Mark as resolved?'),
        content: Text(_item.isLost
            ? 'Confirm that you got your item back.'
            : 'Confirm that the item was returned to its owner.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(110, 44)),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes, resolved')),
        ],
      ),
    );
    if (ok != true) return;
    final updated = await Storage.markResolved(_item.id, widget.user.id);
    if (!mounted) return;
    if (updated != null) {
      setState(() => _item = updated);
      _snack('Report marked as resolved');
    } else {
      _snack('Could not update this report');
    }
  }

  Widget _info(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.muted)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink)),
                ]),
          ),
        ]),
      );

  Widget _card(List<Widget> children) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: children),
      );

  @override
  Widget build(BuildContext context) {
    final i = _item;
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        // ---------- hero ----------
        Stack(children: [
          SizedBox(
            height: 300,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(32)),
              child: ItemPhoto(
                base64: i.photoBase64,
                width: double.infinity,
                height: 300,
                radius: 0,
                isLost: i.isLost,
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(32)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.35),
                    Colors.transparent,
                    Colors.black.withOpacity(0.25),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: AppColors.ink),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ]),

        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Wrap(spacing: 8, runSpacing: 6, children: [
                  TypeBadge(isLost: i.isLost),
                  StatusBadge(resolved: i.resolved),
                ]),
                const SizedBox(height: 10),
                Text(i.name,
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink)),
                const SizedBox(height: 18),

                if (i.resolved)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.resolvedGradient,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(children: [
                      const Icon(Icons.verified_rounded,
                          color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('This case is resolved',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16)),
                              if (i.resolvedAt != null)
                                Text('Closed on ${formatDate(i.resolvedAt!)}',
                                    style: TextStyle(
                                        color:
                                            Colors.white.withOpacity(0.9))),
                            ]),
                      ),
                    ]),
                  ),

                _card([
                  _info(Icons.notes_rounded, 'Description', i.description),
                  _info(Icons.category_outlined, 'Category', i.category),
                  _info(Icons.event_outlined,
                      i.isLost ? 'Date lost' : 'Date found',
                      formatDate(i.date)),
                  _info(Icons.place_outlined,
                      i.isLost ? 'Last seen at' : 'Found at', i.location),
                  _info(Icons.flag_outlined, 'Report type',
                      i.isLost ? 'Lost item' : 'Found item'),
                ]),

                // ---------- contact (Epic 4.1) ----------
                _card([
                  Text(_isOwner ? 'Your contact details' : 'Contact the reporter',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink)),
                  const SizedBox(height: 8),
                  _info(Icons.person_outline_rounded, 'Reported by',
                      i.ownerName),
                  _info(
                      _contactIsEmail
                          ? Icons.alternate_email_rounded
                          : Icons.phone_outlined,
                      _contactIsEmail ? 'Email' : 'Phone',
                      i.contact.isEmpty ? 'Not provided' : i.contact),
                  if (!_isOwner && i.contact.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _contactReporter,
                          icon: Icon(_contactIsEmail
                              ? Icons.mail_outline_rounded
                              : Icons.call_outlined),
                          label: Text(_contactIsEmail ? 'Send email' : 'Call'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _copy,
                          icon: const Icon(Icons.copy_rounded),
                          label: const Text('Copy'),
                        ),
                      ),
                    ]),
                  ],
                ]),

                // ---------- resolve (Epic 4.2) ----------
                if (_isOwner && !i.resolved)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: AppColors.found),
                    onPressed: _resolve,
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('Mark as resolved'),
                  ),
                if (!_isOwner && !i.resolved)
                  const Center(
                    child: Text('Only the reporter can mark this as resolved.',
                        style: TextStyle(color: AppColors.muted)),
                  ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
