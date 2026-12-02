import 'package:flutter/material.dart';
import 'package:login_rive_animation/models/reptile.dart';
import 'package:login_rive_animation/services/herpetario_api.dart';
import 'package:login_rive_animation/widgets/date_field.dart';
import 'package:login_rive_animation/widgets/photo_picker_field.dart';

/// Creates a reptile when [reptile] is null, otherwise edits it.
/// Pops `true` once the server saved it.
class ReptileFormScreen extends StatefulWidget {
  const ReptileFormScreen({super.key, this.reptile});

  final Reptile? reptile;

  @override
  State<ReptileFormScreen> createState() => _ReptileFormScreenState();
}

class _ReptileFormScreenState extends State<ReptileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.reptile?.name);
  late final _weight = TextEditingController(
    text: _grams(widget.reptile?.weightGrams),
  );
  late final _notes = TextEditingController(text: widget.reptile?.notes);
  late int? _speciesId = widget.reptile?.species.id;
  late String? _sex = widget.reptile?.sex;
  late DateTime? _birthDate = widget.reptile?.birthDate;
  late DateTime? _lastFeeding = widget.reptile?.lastFeeding;
  late String? _imageUrl = widget.reptile?.imageUrl;
  bool _uploadingPhoto = false;
  Future<List<Species>> _species = HerpetarioApi.fetchSpecies();
  bool _saving = false;

  static String _grams(double? g) =>
      g == null ? '' : g.toStringAsFixed(g % 1 == 0 ? 0 : 1);

  Future<void> _pickDate(
    DateTime? current,
    ValueChanged<DateTime> onPicked,
  ) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? today,
      firstDate: DateTime(1980),
      lastDate: today,
    );
    if (picked != null) setState(() => onPicked(picked));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final payload = reptilePayload(
      name: _name.text,
      speciesId: _speciesId!,
      sex: _sex,
      birthDate: _birthDate,
      weightGrams: double.tryParse(_weight.text.replaceAll(',', '.')),
      lastFeeding: _lastFeeding,
      imageUrl: _imageUrl,
      notes: _notes.text,
    );
    try {
      final existing = widget.reptile;
      final saved = existing == null
          ? await HerpetarioApi.createReptile(payload)
          : await HerpetarioApi.updateReptile(existing.id, payload);
      messenger.showSnackBar(
        SnackBar(content: Text('${saved.name} was saved to the herpetarium')),
      );
      navigator.pop(true);
    } catch (e) {
      debugPrint('Saving reptile failed: $e');
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save. Check your connection.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.reptile;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing == null ? 'New reptile' : 'Edit ${editing.name}'),
      ),
      body: FutureBuilder<List<Species>>(
        future: _species,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: TextButton.icon(
                // Block body: returning the Future from setState breaks the rebuild.
                onPressed: () => setState(() {
                  _species = HerpetarioApi.fetchSpecies();
                }),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Could not load the species. Retry'),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Form(
                key: _formKey,
                // Re-validates a field as it is edited, so a fixed error disappears.
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    PhotoPickerField(
                      imageUrl: _imageUrl,
                      onChanged: (url) => setState(() => _imageUrl = url),
                      onBusyChanged: (busy) =>
                          setState(() => _uploadingPhoto = busy),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (v) =>
                          (v ?? '').trim().isEmpty ? 'Give it a name' : null,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<int>(
                      initialValue: _speciesId,
                      decoration: const InputDecoration(labelText: 'Species'),
                      items: [
                        for (final s in snapshot.requireData)
                          DropdownMenuItem(
                            value: s.id,
                            child: Text(s.commonName),
                          ),
                      ],
                      onChanged: (id) => setState(() => _speciesId = id),
                      validator: (id) => id == null ? 'Choose a species' : null,
                    ),
                    const SizedBox(height: 14),
                    SegmentedButton<String>(
                      emptySelectionAllowed: true,
                      segments: const [
                        ButtonSegment(
                          value: 'F',
                          label: Text('Female'),
                          icon: Icon(Icons.female_rounded),
                        ),
                        ButtonSegment(
                          value: 'M',
                          label: Text('Male'),
                          icon: Icon(Icons.male_rounded),
                        ),
                      ],
                      selected: {?_sex},
                      onSelectionChanged: (s) =>
                          setState(() => _sex = s.firstOrNull),
                    ),
                    const SizedBox(height: 14),
                    DateField(
                      label: 'Birth date',
                      value: _birthDate,
                      onTap: () => _pickDate(_birthDate, (d) => _birthDate = d),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _weight,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Weight (g)',
                      ),
                      validator: (v) {
                        final text = (v ?? '').trim().replaceAll(',', '.');
                        if (text.isEmpty) return null;
                        final grams = double.tryParse(text);
                        return grams == null || grams <= 0
                            ? 'Enter a weight above 0'
                            : null;
                      },
                    ),
                    const SizedBox(height: 14),
                    DateField(
                      label: 'Last meal',
                      value: _lastFeeding,
                      onTap: () =>
                          _pickDate(_lastFeeding, (d) => _lastFeeding = d),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _notes,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: _saving || _uploadingPhoto ? null : _save,
                      child: _saving
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              editing == null
                                  ? 'Add to herpetarium'
                                  : 'Save changes',
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    _notes.dispose();
    super.dispose();
  }
}
