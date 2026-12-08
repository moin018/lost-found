import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../models/item_report.dart';
import '../services/storage.dart';
import '../theme.dart';
import '../widgets/item_photo.dart';
import 'item_detail_screen.dart';
import 'report_form_screen.dart';

/// Epic 3 - listing, search and filtering (+ Epic 4 status filter).
class HomeScreen extends StatefulWidget {
  final AppUser user;
  final VoidCallback onLogout;
  const HomeScreen({super.key, required this.user, required this.onLogout});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _Wide extends StatelessWidget {
  final Widget child;
  const _Wide({required this.child});
  @override
  Widget build(BuildContext context) => Center(
      child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820), child: child));
}

class _HomeScreenState extends State<HomeScreen> {
  List<ItemReport> _all = [];
  final _search = TextEditingController();
  String _type = 'all';
  String _category = 'All';
  String _status = 'active';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reload() => setState(() => _all = Storage.items());

  Future<void> _newReport(String type) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
          builder: (_) => ReportFormScreen(type: type, user: widget.user)),
    );
    if (saved == true) {
      _reload();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                '${type == 'lost' ? 'Lost' : 'Found'} item report saved')));
      }
    }
  }

  void _chooseReportType() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Text('What would you like to report?',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _ChoiceTile(
              gradient: AppColors.lostGradient,
              icon: Icons.search,
              title: 'I lost something',
              subtitle: 'Describe it so others can help you find it',
              onTap: () {
                Navigator.pop(context);
                _newReport('lost');
              },
            ),
            const SizedBox(height: 12),
            _ChoiceTile(
              gradient: AppColors.foundGradient,
              icon: Icons.volunteer_activism,
              title: 'I found something',
              subtitle: 'Help return it to its owner',
              onTap: () {
                Navigator.pop(context);
                _newReport('found');
              },
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Log out?'),
        content: const Text('You will need to log in again to continue.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              style: FilledButton.styleFrom(
                  minimumSize: const Size(100, 44)),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Log out')),
        ],
      ),
    );
    if (ok == true) widget.onLogout();
  }

  Widget _chip(String label, String value) {
    final selected = _type == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _type = value),
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        side: BorderSide(
            color: selected ? AppColors.primary : const Color(0xFFE5E7EB)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: TextStyle(
            color: selected ? Colors.white : AppColors.ink,
            fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = filterItems(_all,
        query: _search.text,
        type: _type,
        category: _category,
        status: _status);
    final lostOpen = _all.where((i) => i.isLost && !i.resolved).length;
    final foundOpen = _all.where((i) => !i.isLost && !i.resolved).length;
    final resolved = _all.where((i) => i.resolved).length;
    final first = widget.user.name.trim().split(' ').first;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _chooseReportType,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Report item',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ---------- gradient header ----------
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: SafeArea(
              bottom: false,
              child: _Wide(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  child: Column(children: [
                    Row(children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        child: Text(
                            first.isEmpty ? '?' : first[0].toUpperCase(),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Hello, $first',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800)),
                              Text('Let\'s reunite someone with their item',
                                  style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 13)),
                            ]),
                      ),
                      IconButton(
                        tooltip: 'Log out',
                        icon: const Icon(Icons.logout_rounded,
                            color: Colors.white),
                        onPressed: _confirmLogout,
                      ),
                    ]),
                    const SizedBox(height: 20),
                    Row(children: [
                      _Stat(
                          icon: Icons.search,
                          value: lostOpen,
                          label: 'Lost'),
                      const SizedBox(width: 10),
                      _Stat(
                          icon: Icons.volunteer_activism,
                          value: foundOpen,
                          label: 'Found'),
                      const SizedBox(width: 10),
                      _Stat(
                          icon: Icons.verified,
                          value: resolved,
                          label: 'Resolved'),
                    ]),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search by name, keyword or place',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => setState(_search.clear)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),

          // ---------- filters ----------
          _Wide(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      _chip('All', 'all'),
                      _chip('Lost', 'lost'),
                      _chip('Found', 'found'),
                    ]),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _category,
                          isExpanded: true,
                          decoration: const InputDecoration(
                              labelText: 'Category',
                              prefixIcon:
                                  Icon(Icons.category_outlined)),
                          items: ['All', ...kCategories]
                              .map((c) => DropdownMenuItem(
                                  value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _category = v ?? 'All'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _status,
                          isExpanded: true,
                          decoration: const InputDecoration(
                              labelText: 'Status',
                              prefixIcon: Icon(Icons.flag_outlined)),
                          items: const [
                            DropdownMenuItem(
                                value: 'active', child: Text('Open')),
                            DropdownMenuItem(
                                value: 'resolved',
                                child: Text('Resolved')),
                            DropdownMenuItem(
                                value: 'all', child: Text('All')),
                          ],
                          onChanged: (v) =>
                              setState(() => _status = v ?? 'active'),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 14),
                    Text(
                        '${results.length} report${results.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600)),
                  ]),
            ),
          ),

          // ---------- list ----------
          if (results.isEmpty)
            _Wide(child: _EmptyState(hasItems: _all.isNotEmpty))
          else
            ...results.map((item) => _Wide(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
                    child: _ItemCard(
                      item: item,
                      onTap: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ItemDetailScreen(
                                    item: item, user: widget.user)));
                        _reload(); // pick up resolved changes
                      },
                    ),
                  ),
                )),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;
  const _Stat({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.16),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.18)),
        ),
        child: Row(children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$value',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1.1)),
            Text(label,
                style: TextStyle(
                    color: Colors.white.withOpacity(0.85), fontSize: 12)),
          ]),
        ]),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  final Gradient gradient;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ChoiceTile({
    required this.gradient,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            gradient: gradient, borderRadius: BorderRadius.circular(20)),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800)),
                  Text(subtitle,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 13)),
                ]),
          ),
          const Icon(Icons.arrow_forward_rounded, color: Colors.white),
        ]),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final ItemReport item;
  final VoidCallback onTap;
  const _ItemCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final stripe = item.resolved
        ? AppColors.muted
        : (item.isLost ? AppColors.lost : AppColors.found);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.white,
          child: InkWell(
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                Container(width: 6, color: stripe),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      Opacity(
                        opacity: item.resolved ? 0.55 : 1,
                        child: ItemPhoto(
                            base64: item.photoBase64,
                            width: 92,
                            height: 92,
                            isLost: item.isLost),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(spacing: 6, runSpacing: 4, children: [
                              TypeBadge(isLost: item.isLost),
                              if (item.resolved)
                                const StatusBadge(resolved: true),
                            ]),
                            const SizedBox(height: 6),
                            Text(item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink)),
                            const SizedBox(height: 2),
                            Text(item.category,
                                style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13)),
                            const SizedBox(height: 6),
                            Row(children: [
                              const Icon(Icons.place_outlined,
                                  size: 15, color: AppColors.muted),
                              const SizedBox(width: 3),
                              Expanded(
                                  child: Text(item.location,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 13))),
                            ]),
                            const SizedBox(height: 2),
                            Row(children: [
                              const Icon(Icons.event_outlined,
                                  size: 15, color: AppColors.muted),
                              const SizedBox(width: 3),
                              Text(formatDate(item.date),
                                  style: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 13)),
                            ]),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: Color(0xFFD1D5DB)),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasItems;
  const _EmptyState({required this.hasItems});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle),
          child: Icon(hasItems ? Icons.search_off_rounded : Icons.inbox_rounded,
              size: 46, color: AppColors.primary),
        ),
        const SizedBox(height: 18),
        Text(hasItems ? 'No matching reports' : 'No reports yet',
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.ink)),
        const SizedBox(height: 6),
        Text(
            hasItems
                ? 'Try a different keyword or clear your filters.'
                : 'Tap "Report item" to add the first lost or found item.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted)),
      ]),
    );
  }
}
