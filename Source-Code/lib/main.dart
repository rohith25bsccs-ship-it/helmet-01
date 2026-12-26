import 'package:flutter/material.dart';

const _ink = Color(0xFF183B3A);
const _teal = Color(0xFF157A72);
const _mint = Color(0xFFE7F3EE);
const _paper = Color(0xFFF7F8F4);

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

void main() {
  runApp(const HelmetCheckApp());
}

class HelmetCheckApp extends StatelessWidget {
  const HelmetCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _teal,
      brightness: Brightness.light,
      surface: _paper,
    );
    return MaterialApp(
      title: 'HelmetCheck',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: _paper,
        appBarTheme: const AppBarTheme(
          backgroundColor: _paper,
          foregroundColor: _ink,
          centerTitle: false,
        ),
      ),
      home: const HelmetHome(),
    );
  }
}

class HelmetHome extends StatefulWidget {
  const HelmetHome({super.key});

  @override
  State<HelmetHome> createState() => _HelmetHomeState();
}

class _HelmetHomeState extends State<HelmetHome> {
  int _tab = 0;
  int _impactCount = 0;
  String _helmetName = 'My helmet';
  DateTime? _purchaseDate;
  String? _certificationNumber;
  final List<String> _events = [];

  void _addEvent(String event) {
    setState(() => _events.insert(0, event));
  }

  void _logImpact() {
    showDialog<void>(
      context: context,
      builder: (context) => _ImpactDialog(
        onSave: (severity) {
          setState(() {
            _impactCount++;
            _events.insert(0, '$severity impact logged · Today');
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Follow the manufacturer’s guidance after any impact.',
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _editHelmet() async {
    final result = await showDialog<_HelmetRecord>(
      context: context,
      builder: (context) => _HelmetDetailsDialog(
        name: _helmetName,
        purchaseDate: _purchaseDate,
        certificationNumber: _certificationNumber,
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      _helmetName = result.name;
      _purchaseDate = result.purchaseDate;
      _certificationNumber = result.certificationNumber;
      _events.insert(0, 'Helmet details updated · Today');
    });
  }

  Future<void> _scanLabel() async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Check certification label'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Camera scanning is not enabled in this starter. Enter the label '
              'number manually to save it for your records.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Certification number',
                hintText: 'e.g. IS 4151:2015',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save label'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || code == null || code.isEmpty) return;
    setState(() {
      _certificationNumber = code;
      _events.insert(0, 'Certification label saved · $code');
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Saved for your records. HelmetCheck cannot verify authenticity.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _DashboardPage(
        impactCount: _impactCount,
        helmetName: _helmetName,
        purchaseDate: _purchaseDate,
        certificationNumber: _certificationNumber,
        onScan: _scanLabel,
        onLogImpact: _logImpact,
        onEditHelmet: _editHelmet,
        onInspect: () => setState(() => _tab = 1),
      ),
      _InspectionPage(
        onLogImpact: _logImpact,
        onSaveInspection: () => _addEvent('Safety inspection saved · Today'),
      ),
      _HistoryPage(events: _events),
      const _ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _teal,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.shield_outlined,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'HelmetCheck',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Scan certification label',
            onPressed: _scanLabel,
            icon: const Icon(Icons.document_scanner_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check_rounded),
            label: 'Inspect',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage({
    required this.impactCount,
    required this.helmetName,
    required this.purchaseDate,
    required this.certificationNumber,
    required this.onScan,
    required this.onLogImpact,
    required this.onEditHelmet,
    required this.onInspect,
  });

  final int impactCount;
  final String helmetName;
  final DateTime? purchaseDate;
  final String? certificationNumber;
  final VoidCallback onScan;
  final VoidCallback onLogImpact;
  final VoidCallback onEditHelmet;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(
          'YOUR RIDE, SAFER',
          style: TextStyle(
            color: _teal,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Good morning, Rider',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: _ink,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.7,
              ),
        ),
        const SizedBox(height: 18),
        _HelmetStatusCard(
          impactCount: impactCount,
          helmetName: helmetName,
          purchaseDate: purchaseDate,
          certificationNumber: certificationNumber,
          onEdit: onEditHelmet,
          onInspect: onInspect,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                icon: Icons.document_scanner_outlined,
                title: 'Check label',
                subtitle: 'Save certification',
                color: _teal,
                onTap: onScan,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAction(
                icon: Icons.warning_amber_rounded,
                title: 'Log an impact',
                subtitle: 'Record a drop or hit',
                color: const Color(0xFFB9682B),
                onTap: onLogImpact,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Safety checklist',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _ink,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            TextButton(onPressed: onInspect, child: const Text('View all')),
          ],
        ),
        const SizedBox(height: 4),
        const _ChecklistPreview(
          icon: Icons.circle_outlined,
          title: 'Shell & visor',
          subtitle: 'Look for cracks, dents, or deep scratches',
        ),
        const _ChecklistPreview(
          icon: Icons.circle_outlined,
          title: 'Strap & buckle',
          subtitle: 'Check stitching and secure fastening',
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3E4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF3D7B5)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFAA6526)),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Replace a helmet after a significant impact, even if damage '
                  'isn’t visible. Follow the manufacturer’s guidance.',
                  style: TextStyle(color: Color(0xFF68451F), height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HelmetStatusCard extends StatelessWidget {
  const _HelmetStatusCard({
    required this.impactCount,
    required this.helmetName,
    required this.purchaseDate,
    required this.certificationNumber,
    required this.onEdit,
    required this.onInspect,
  });

  final int impactCount;
  final String helmetName;
  final DateTime? purchaseDate;
  final String? certificationNumber;
  final VoidCallback onEdit;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_ink, Color(0xFF245D55)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(33, 255, 255, 255),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.sports_motorsports_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HELMET RECORD',
                      style: TextStyle(
                        color: Color(0xFFB8D7CE),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      helmetName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit helmet details',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Purchase date',
                  style: TextStyle(color: Color(0xFFD8E9E3), fontSize: 13),
                ),
              ),
              Text(
                purchaseDate == null ? 'Not set' : _formatDate(purchaseDate!),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.verified_outlined,
                  color: Color(0xFFB8D7CE), size: 14),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  certificationNumber == null
                      ? 'Certification label not saved'
                      : 'Label saved · $certificationNumber',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFD8E9E3),
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                '$impactCount impacts',
                style: const TextStyle(
                  color: Color(0xFFD8E9E3),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onInspect,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(
                  color: Color.fromARGB(115, 255, 255, 255),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Run a safety check'),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Check the manufacturer’s guidance for service life and replacement.',
            style: TextStyle(color: Color(0xFFB8D7CE), fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 13),
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF71807C), fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChecklistPreview extends StatelessWidget {
  const _ChecklistPreview({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: _teal, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style:
                      const TextStyle(color: Color(0xFF71807C), fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA7A2)),
        ],
      ),
    );
  }
}

class _InspectionPage extends StatefulWidget {
  const _InspectionPage({
    required this.onLogImpact,
    required this.onSaveInspection,
  });

  final VoidCallback onLogImpact;
  final VoidCallback onSaveInspection;

  @override
  State<_InspectionPage> createState() => _InspectionPageState();
}

class _InspectionPageState extends State<_InspectionPage> {
  final Map<String, bool> _checks = {
    'Shell has no cracks, dents, or soft spots': false,
    'Visor moves smoothly and has clear visibility': false,
    'Straps have no fraying or torn stitching': false,
    'Buckle closes securely and releases correctly': false,
    'Padding is firmly attached and not compressed': false,
    'Helmet fits snugly and does not roll off': false,
  };

  @override
  Widget build(BuildContext context) {
    final complete = _checks.values.where((value) => value).length;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Helmet inspection',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: _ink,
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Check each item before your next ride. If you see damage or had a '
          'significant impact, stop using the helmet and follow manufacturer guidance.',
          style: TextStyle(color: Color(0xFF64736F), height: 1.45),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _mint,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(Icons.fact_check_outlined, color: _teal),
              const SizedBox(width: 10),
              Text(
                '$complete of ${_checks.length} checks complete',
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ..._checks.keys.map(
          (item) => CheckboxListTile(
            value: _checks[item],
            onChanged: (value) => setState(() => _checks[item] = value ?? false),
            title: Text(item, style: const TextStyle(fontSize: 14, height: 1.3)),
            activeColor: _teal,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () {
            widget.onSaveInspection();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  complete == _checks.length
                      ? 'Inspection completed. Keep checking regularly.'
                      : 'Inspection saved. Finish the remaining checks when you can.',
                ),
              ),
            );
          },
          icon: const Icon(Icons.check_rounded),
          label: const Text('Save inspection'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: widget.onLogImpact,
          icon: const Icon(Icons.warning_amber_rounded),
          label: const Text('Log a drop or impact'),
        ),
      ],
    );
  }
}

class _HistoryPage extends StatelessWidget {
  const _HistoryPage({required this.events});

  final List<String> events;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Safety history',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: _ink,
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Activity from this session appears here. Records are not saved after closing the app.',
          style: TextStyle(color: Color(0xFF64736F)),
        ),
        const SizedBox(height: 20),
        if (events.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Column(
              children: [
                Icon(Icons.history_rounded, size: 40, color: _teal),
                SizedBox(height: 10),
                Text('No activity yet.'),
              ],
            ),
          ),
        ...events.map(
          (event) => Card(
            color: Colors.white,
            elevation: 0,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _mint,
                child: Icon(
                  event.toLowerCase().contains('impact')
                      ? Icons.warning_amber_rounded
                      : Icons.shield_outlined,
                  color: _teal,
                ),
              ),
              title: Text(event, style: const TextStyle(fontSize: 13)),
              subtitle: const Text('Helmet record'),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Your profile',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: _ink,
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 18),
        const CircleAvatar(
          radius: 34,
          backgroundColor: _mint,
          child: Icon(Icons.person_rounded, size: 35, color: _teal),
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            'Rider',
            style: TextStyle(
              color: _ink,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 22),
        const _ProfileItem(
          icon: Icons.notifications_none_rounded,
          title: 'Reminder guidance',
          subtitle: 'Check the helmet maker’s service-life guidance',
        ),
        const _ProfileItem(
          icon: Icons.privacy_tip_outlined,
          title: 'Privacy',
          subtitle: 'Records stay in memory and clear when the app closes',
        ),
        const _ProfileItem(
          icon: Icons.info_outline_rounded,
          title: 'About HelmetCheck',
          subtitle: 'A safety tracking companion for riders',
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3E4),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text(
            'HelmetCheck provides reminders and record-keeping only. It cannot '
            'certify a helmet or replace professional advice or manufacturer guidance.',
            style: TextStyle(color: Color(0xFF68451F), height: 1.4, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _ProfileItem extends StatelessWidget {
  const _ProfileItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        leading: Icon(icon, color: _teal),
        title: Text(
          title,
          style: const TextStyle(color: _ink, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }
}

class _HelmetRecord {
  const _HelmetRecord({
    required this.name,
    required this.purchaseDate,
    required this.certificationNumber,
  });

  final String name;
  final DateTime? purchaseDate;
  final String? certificationNumber;
}

class _HelmetDetailsDialog extends StatefulWidget {
  const _HelmetDetailsDialog({
    required this.name,
    required this.purchaseDate,
    required this.certificationNumber,
  });

  final String name;
  final DateTime? purchaseDate;
  final String? certificationNumber;

  @override
  State<_HelmetDetailsDialog> createState() => _HelmetDetailsDialogState();
}

class _HelmetDetailsDialogState extends State<_HelmetDetailsDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _certificationController;
  DateTime? _purchaseDate;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _certificationController =
        TextEditingController(text: widget.certificationNumber ?? '');
    _purchaseDate = widget.purchaseDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _certificationController.dispose();
    super.dispose();
  }

  Future<void> _selectPurchaseDate() async {
    final today = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? today,
      firstDate: DateTime(1970),
      lastDate: today,
    );
    if (selected != null && mounted) {
      setState(() => _purchaseDate = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Helmet details'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Helmet name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _selectPurchaseDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                _purchaseDate == null
                    ? 'Set purchase date'
                    : 'Purchased ${_formatDate(_purchaseDate!)}',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _certificationController,
              decoration: const InputDecoration(
                labelText: 'Certification label number (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Saving a label number does not verify certification or authenticity.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64736F)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(
              context,
              _HelmetRecord(
                name: _nameController.text.trim().isEmpty
                    ? 'My helmet'
                    : _nameController.text.trim(),
                purchaseDate: _purchaseDate,
                certificationNumber:
                    _certificationController.text.trim().isEmpty
                        ? null
                        : _certificationController.text.trim(),
              ),
            );
          },
          child: const Text('Save details'),
        ),
      ],
    );
  }
}

class _ImpactDialog extends StatefulWidget {
  const _ImpactDialog({required this.onSave});

  final ValueChanged<String> onSave;

  @override
  State<_ImpactDialog> createState() => _ImpactDialogState();
}

class _ImpactDialogState extends State<_ImpactDialog> {
  String _severity = 'Minor';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Log a drop or impact'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('How serious was the impact?'),
          const SizedBox(height: 10),
          ...['Minor', 'Moderate', 'Severe'].map(
            (severity) => RadioListTile<String>(
              value: severity,
              groupValue: _severity,
              contentPadding: EdgeInsets.zero,
              title: Text(severity),
              onChanged: (value) => setState(() => _severity = value!),
            ),
          ),
          const Text(
            'Even an impact without visible damage can affect protection. Follow '
            'the manufacturer’s inspection or replacement guidance.',
            style: TextStyle(color: Color(0xFF9A4B27), fontSize: 12),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            widget.onSave(_severity);
            Navigator.pop(context);
          },
          child: const Text('Save impact'),
        ),
      ],
    );
  }
}
