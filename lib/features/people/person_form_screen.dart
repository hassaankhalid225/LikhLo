import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/router.dart';
import '../../core/ui.dart';
import '../../data/database.dart';

class PersonFormScreen extends ConsumerWidget {
  const PersonFormScreen({super.key, this.personId});
  final int? personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = personId;
    if (id == null) return const _PersonForm(null);
    return ref
        .watch(personProvider(id))
        .when(
          loading: () => const Scaffold(body: LoadingState()),
          error: (_, _) => Scaffold(
            appBar: AppBar(),
            body: LoadError(onRetry: () => ref.invalidate(personProvider(id))),
          ),
          data: (p) => p == null
              ? MissingPage(context.l10n.personNotFound)
              : _PersonForm(p),
        );
  }
}

class _PersonForm extends ConsumerStatefulWidget {
  const _PersonForm(this.person);
  final Person? person;

  @override
  ConsumerState<_PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends ConsumerState<_PersonForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.person?.name);
  late final _phone = TextEditingController(text: widget.person?.phone);
  late final _note = TextEditingController(text: widget.person?.note);
  bool _saving = false;

  bool get _dirty =>
      !_saving &&
      (_name.text != (widget.person?.name ?? '') ||
          _phone.text != (widget.person?.phone ?? '') ||
          _note.text != (widget.person?.note ?? ''));

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = context.l10n.errorGeneric;
    final ledger = ref.read(ledgerProvider);
    setState(() => _saving = true);
    try {
      final existing = widget.person;
      if (existing == null) {
        final id = await ledger.addPerson(
          name: _name.text,
          phone: _phone.text,
          note: _note.text,
        );
        if (mounted) context.pushReplacement(Routes.person(id));
      } else {
        await ledger.updatePerson(
          existing.id,
          name: _name.text,
          phone: _phone.text,
          note: _note.text,
        );
        if (mounted) context.pop();
      }
    } on Exception {
      if (mounted) setState(() => _saving = false);
      showMessage(messenger, error);
    }
  }

  String? _limit(String? v, int max) =>
      (v ?? '').trim().length > max ? context.l10n.tooLong(max) : null;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = _name.text.trim().toLowerCase();
    final duplicate =
        name.isNotEmpty &&
        (ref.watch(peopleProvider).value ?? const []).any(
          (p) =>
              p.person.id != widget.person?.id &&
              p.person.name.toLowerCase() == name,
        );
    return DiscardGuard(
      dirty: _dirty,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.person == null ? l.addPerson : l.editPerson),
        ),
        body: Form(
          key: _form,
          onChanged: () => setState(() {}),
          child: PageBody(
            children: [
              const SizedBox(height: 8),
              TextFormField(
                key: const ValueKey('person-name'),
                controller: _name,
                autofocus: widget.person == null,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l.name,
                  helperText: duplicate ? l.duplicateName : null,
                ),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? l.nameRequired
                    : _limit(v, maxNameLength),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('person-phone'),
                controller: _phone,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l.phoneOptional),
                validator: (v) => _limit(v, maxPhoneLength),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('person-note'),
                controller: _note,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l.noteOptional,
                  alignLabelWithHint: true,
                ),
                validator: (v) => _limit(v, maxNoteLength),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(l.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
