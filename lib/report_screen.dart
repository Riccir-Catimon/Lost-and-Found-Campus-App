import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'store.dart';

/// Form screen to log a new found item or edit an existing one.
class ReportScreen extends StatefulWidget {
  const ReportScreen({
    super.key,
    required this.store,
    this.existing,
    required this.onSaved,
  });

  final LostFoundStore store;
  final FoundItem? existing;
  final VoidCallback onSaved;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _location;
  late final TextEditingController _description;

  late String _category;
  late DateTime _dateFound;
  String? _photoBase64;
  String? _photoName;
  String? _photoError;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.existing?.title ?? '');
    _location = TextEditingController(text: widget.existing?.location ?? '');
    _description =
        TextEditingController(text: widget.existing?.description ?? '');
    _category = widget.existing?.category ?? itemCategories.first;
    _dateFound = widget.existing?.dateFound ?? DateTime.now();
    _photoBase64 = widget.existing?.photoBase64;
    _photoName = widget.existing?.photoName;
  }

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateFound.isAfter(now) ? now : _dateFound,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _dateFound = picked);
  }

  Future<void> _pickPhoto() async {
    final PlatformFile? file = await FilePicker.pickFile(
      dialogTitle: 'Select Item Photo (Optional)',
      type: FileType.image,
    );
    if (file == null || !mounted) return;
    final List<int> bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.length > 1024 * 1024) {
      setState(() => _photoError = 'Image must be smaller than 1MB.');
      return;
    }
    setState(() {
      _photoName = file.name;
      _photoBase64 = base64Encode(bytes);
      _photoError = null;
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final FoundItem item = FoundItem(
      id: widget.existing?.id ?? 'item-${DateTime.now().microsecondsSinceEpoch}',
      title: _title.text.trim(),
      category: _category,
      location: _location.text.trim(),
      dateFound: _dateFound,
      description: _description.text.trim(),
      status: widget.existing?.status ?? ItemStatus.unclaimed,
      photoBase64: _photoBase64,
      photoName: _photoName,
    );

    await widget.store.saveItem(item);
    if (!mounted) return;

    if (widget.existing == null) {
      _title.clear();
      _location.clear();
      _description.clear();
      setState(() {
        _photoBase64 = null;
        _photoName = null;
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved "${item.title}".')),
    );
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool editing = widget.existing != null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        editing ? 'Edit Found Item' : 'Log a Found Item',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _title,
                        decoration:
                            const InputDecoration(labelText: 'Item Name'),
                        validator: (String? v) =>
                            (v == null || v.trim().length < 3)
                                ? 'Enter an item name (at least 3 characters).'
                                : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration:
                            const InputDecoration(labelText: 'Category'),
                        items: itemCategories
                            .map((String c) => DropdownMenuItem<String>(
                                value: c, child: Text(c)))
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) setState(() => _category = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _location,
                        decoration:
                            const InputDecoration(labelText: 'Location Found'),
                        validator: (String? v) =>
                            (v == null || v.trim().length < 3)
                                ? 'Specify where the item was found.'
                                : null,
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: _pickDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date Found',
                            suffixIcon: Icon(Icons.calendar_today_outlined),
                          ),
                          child: Text(formatDate(_dateFound)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _description,
                        maxLines: 3,
                        decoration:
                            const InputDecoration(labelText: 'Description'),
                        validator: (String? v) =>
                            (v == null || v.trim().length < 10)
                                ? 'Enter at least 10 characters.'
                                : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          OutlinedButton.icon(
                            onPressed: _pickPhoto,
                            icon: const Icon(Icons.photo_camera_outlined),
                            label: const Text('Attach Photo'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _photoName ?? 'Optional photo',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (_photoError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            _photoError!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF0F172A),
                          ),
                          child: Text(
                            editing ? 'Save Changes' : 'Submit Found Item',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
