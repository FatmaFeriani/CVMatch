import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/api.dart';
import '../../data/providers.dart';

class AddOfferScreen extends ConsumerStatefulWidget {
  const AddOfferScreen({super.key});

  @override
  ConsumerState<AddOfferScreen> createState() => _AddOfferScreenState();
}

class _AddOfferScreenState extends ConsumerState<AddOfferScreen> {
  static const _contracts = [
    'Full-time',
    'Internship',
    'Contract',
    'Freelance',
  ];

  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _company = TextEditingController();
  final _location = TextEditingController();
  final _description = TextEditingController();
  String _contract = _contracts.first;
  bool _remote = false;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _company.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(apiProvider)
          .createOffer(
            title: _title.text.trim(),
            company: _company.text.trim(),
            location: _location.text.trim(),
            contract: _contract,
            remote: _remote,
            description: _description.text.trim(),
          );
      if (!mounted) return;
      ref.invalidate(offersProvider);
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    String? Function(String?) atLeast(int n, String message) =>
        (v) => (v ?? '').trim().length < n ? message : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Add a job offer')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Job title'),
              validator: atLeast(2, 'Enter the job title'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _company,
              decoration: const InputDecoration(labelText: 'Company'),
              validator: atLeast(1, 'Enter the company'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(labelText: 'Location'),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final c in _contracts)
                  ChoiceChip(
                    label: Text(c),
                    selected: _contract == c,
                    onSelected: (_) => setState(() => _contract = c),
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Remote'),
              value: _remote,
              onChanged: (v) => setState(() => _remote = v),
            ),
            TextFormField(
              controller: _description,
              minLines: 7,
              maxLines: 14,
              decoration: const InputDecoration(
                labelText: 'Job description',
                alignLabelWithHint: true,
              ),
              validator: atLeast(20, 'Write at least 20 characters'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Analyzing the offer…' : 'Publish offer'),
            ),
          ],
        ),
      ),
    );
  }
}
