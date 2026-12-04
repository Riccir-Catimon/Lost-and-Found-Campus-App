import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'item_card.dart';
import 'models.dart';
import 'report_screen.dart';
import 'store.dart';

/// Shows full details for one item plus the claim verification modal.
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.itemId, required this.store});

  final String itemId;
  final LostFoundStore store;

  Future<void> _deleteItem(BuildContext context, FoundItem item) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Delete "${item.title}"?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await store.deleteItem(item.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final FoundItem? item = store.findItem(itemId);
        if (item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Item Details')),
            body: const Center(child: Text('Item no longer exists.')),
          );
        }

        final bool canClaim = item.status == ItemStatus.unclaimed;
        final List<ClaimRequest> itemClaims = store.claimsForItem(item.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Item Details'),
            actions: <Widget>[
              if (store.isStaff) ...<Widget>[
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (BuildContext _) => Scaffold(
                        appBar: AppBar(title: const Text('Edit Found Item')),
                        body: ReportScreen(
                          store: store,
                          existing: item,
                          onSaved: () => Navigator.pop(context),
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteItem(context, item),
                ),
              ],
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ItemPhotoBox(photoBase64: item.photoBase64, height: 210),
                      const SizedBox(height: 14),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Text(
                                    item.category.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusChip(status: item.status),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.title,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text('Location: ${item.location}'),
                              Text('Date Found: ${formatDate(item.dateFound)}'),
                              const Divider(height: 22),
                              const Text(
                                'Description',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(item.description),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: canClaim
                                      ? () => showClaimDialog(
                                            context: context,
                                            item: item,
                                            store: store,
                                          )
                                      : null,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF2563EB),
                                  ),
                                  child: Text(
                                    canClaim
                                        ? 'Claim This Item'
                                        : item.status.label,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (itemClaims.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 14),
                        const Text(
                          'Claim Status',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...itemClaims.map(
                          (ClaimRequest c) => Card(
                            child: ListTile(
                              title: Text(
                                store.isStaff
                                    ? '${c.claimantName} (${c.studentIdNumber})'
                                    : 'Claim submitted ${formatDate(c.submittedAt)}',
                              ),
                              subtitle: store.isStaff
                                  ? Text('${c.proofDescription}\nID: ${c.idFileName}')
                                  : null,
                              trailing: Text(c.status.label),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Opens the `Submit Claim Verification` dialog from the Figma wireframe.
Future<void> showClaimDialog({
  required BuildContext context,
  required FoundItem item,
  required LostFoundStore store,
}) async {
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (BuildContext _) => _ClaimDialog(item: item, store: store),
  );
  if (ok == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Claim submitted for "${item.title}".')),
    );
  }
}

class _ClaimDialog extends StatefulWidget {
  const _ClaimDialog({required this.item, required this.store});

  final FoundItem item;
  final LostFoundStore store;

  @override
  State<_ClaimDialog> createState() => _ClaimDialogState();
}

class _ClaimDialogState extends State<_ClaimDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _studentId = TextEditingController();
  final TextEditingController _proof = TextEditingController();
  String? _fileName;
  String? _fileError;

  @override
  void dispose() {
    _name.dispose();
    _studentId.dispose();
    _proof.dispose();
    super.dispose();
  }

  Future<void> _pickIdFile() async {
    final PlatformFile? file = await FilePicker.pickFile(
      dialogTitle: 'Select Student ID Verification File',
      type: FileType.custom,
      allowedExtensions: <String>['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (file == null || !mounted) return;
    setState(() {
      _fileName = file.name;
      _fileError = null;
    });
  }

  Future<void> _submit() async {
    final bool valid = _formKey.currentState?.validate() ?? false;
    if (_fileName == null) {
      setState(() => _fileError = 'Please upload your Student ID verification file.');
    }
    if (!valid || _fileName == null) return;

    await widget.store.submitClaim(
      ClaimRequest(
        id: 'claim-${DateTime.now().microsecondsSinceEpoch}',
        itemId: widget.item.id,
        itemTitle: widget.item.title,
        claimantName: _name.text.trim(),
        studentIdNumber: _studentId.text.trim(),
        proofDescription: _proof.text.trim(),
        idFileName: _fileName!,
        submittedAt: DateTime.now(),
        status: ClaimStatus.pending,
      ),
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Submit Claim Verification',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                Text(
                  'ITEM: ${widget.item.title.toUpperCase()}',
                  style:
                      const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: (String? v) =>
                      (v == null || v.trim().length < 2)
                          ? 'Enter your full name.'
                          : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _studentId,
                  decoration:
                      const InputDecoration(labelText: 'Student ID Number'),
                  validator: (String? v) =>
                      (v == null || v.trim().length < 4)
                          ? 'Enter a valid Student ID.'
                          : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _proof,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Detailed Description of Proof',
                    hintText:
                        'Describe unique contents, brand tags, or identifiers...',
                  ),
                  validator: (String? v) =>
                      (v == null || v.trim().length < 10)
                          ? 'Describe proof (at least 10 characters).'
                          : null,
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _pickIdFile,
                  icon: const Icon(Icons.upload_outlined, size: 18),
                  label: Text(
                    _fileName ?? 'Upload Student ID (JPG, PNG, PDF)',
                  ),
                ),
                if (_fileError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _fileError!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                        ),
                        child: const Text('Submit Claim'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
