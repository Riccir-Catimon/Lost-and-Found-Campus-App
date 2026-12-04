import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'store.dart';

/// Staff login screen and claim verification queue.
class StaffScreen extends StatefulWidget {
  const StaffScreen({
    super.key,
    required this.store,
    required this.onOpenItem,
  });

  final LostFoundStore store;
  final ValueChanged<FoundItem> onOpenItem;

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  final GlobalKey<FormState> _loginKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _pin = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pin.dispose();
    super.dispose();
  }

  void _login() {
    if (!(_loginKey.currentState?.validate() ?? false)) return;
    final bool ok = widget.store.loginStaff(_email.text, _pin.text);
    setState(() => _error = ok ? null : 'Invalid staff email or PIN.');
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.store.isStaff) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _loginKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Staff Portal Log In',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _email,
                          decoration: const InputDecoration(
                            labelText: 'Staff Email',
                            hintText: LostFoundStore.demoStaffEmail,
                          ),
                          validator: (String? v) =>
                              (v == null || !v.contains('@'))
                                  ? 'Enter a valid email.'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _pin,
                          obscureText: true,
                          decoration:
                              const InputDecoration(labelText: 'Access PIN'),
                          validator: (String? v) =>
                              (v == null || v.length < 4)
                                  ? 'Enter at least 4 characters.'
                                  : null,
                        ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _login,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF0F172A),
                            ),
                            child: const Text('Log In as Staff'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Demo: ${LostFoundStore.demoStaffEmail} / ${LostFoundStore.demoStaffPin}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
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

    final List<ClaimRequest> pending = widget.store.pendingClaims;
    final List<ClaimRequest> history = widget.store.claims
        .where((ClaimRequest c) => c.status != ClaimStatus.pending)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Staff Claim Review Panel',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: widget.store.resetDemoData,
                          child: const Text('Reset Demo'),
                        ),
                        OutlinedButton(
                          onPressed: widget.store.logoutStaff,
                          child: const Text('Log Out'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Pending Claims (${pending.length})',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (pending.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text('No pending claims right now.'),
                    ),
                  )
                else
                  ...pending.map((ClaimRequest c) => _claimTile(c, true)),
                if (history.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  Text(
                    'Reviewed Claims (${history.length})',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...history.map((ClaimRequest c) => _claimTile(c, false)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _claimTile(ClaimRequest claim, bool isPending) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: InkWell(
                    onTap: () {
                      final FoundItem? item =
                          widget.store.findItem(claim.itemId);
                      if (item != null) widget.onOpenItem(item);
                    },
                    child: Text(
                      claim.itemTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ),
                ),
                Text(claim.status.label),
              ],
            ),
            const SizedBox(height: 4),
            Text('${claim.claimantName} · ID: ${claim.studentIdNumber}'),
            Text('Proof: ${claim.proofDescription}'),
            Text(
              'ID File: ${claim.idFileName} · ${formatDate(claim.submittedAt)}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            if (isPending) ...<Widget>[
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  OutlinedButton(
                    onPressed: () => widget.store.rejectClaim(claim.id),
                    child: const Text('Reject'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => widget.store.approveClaim(claim.id),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0F766E),
                    ),
                    child: const Text('Approve & Mark Claimed'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
