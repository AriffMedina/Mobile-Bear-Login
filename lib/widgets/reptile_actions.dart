import 'package:flutter/material.dart';
import 'package:login_rive_animation/models/reptile.dart';
import 'package:login_rive_animation/screens/reptile_form_screen.dart';
import 'package:login_rive_animation/services/herpetario_api.dart';

/// Owner actions inside the detail sheet. Every success closes the sheet and
/// calls [onChanged] so the catalog reloads with what the server saved.
class ReptileActions extends StatefulWidget {
  const ReptileActions({
    super.key,
    required this.reptile,
    required this.today,
    required this.onChanged,
  });

  final Reptile reptile;
  final DateTime today;
  final Future<void> Function() onChanged;

  @override
  State<ReptileActions> createState() => _ReptileActionsState();
}

class _ReptileActionsState extends State<ReptileActions> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String doneMessage) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(doneMessage)));
      await widget.onChanged();
    } catch (e) {
      debugPrint('Reptile action failed: $e');
      if (mounted) setState(() => _busy = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo completar. Revisa tu conexión.')),
      );
    }
  }

  Future<void> _edit() async {
    final navigator = Navigator.of(context);
    final saved = await navigator.push<bool>(
      MaterialPageRoute(builder: (_) => ReptileFormScreen(reptile: widget.reptile)),
    );
    if (saved != true) return;
    navigator.pop();
    await widget.onChanged();
  }

  Future<void> _confirmDelete() async {
    final name = widget.reptile.name;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar a $name?'),
        content: const Text('Se borrará su ficha del herpetario. Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run(() => HerpetarioApi.deleteReptile(widget.reptile.id), '$name se eliminó del herpetario');
  }

  @override
  Widget build(BuildContext context) {
    final reptile = widget.reptile;
    final fedToday = reptile.fedOn(widget.today);
    final danger = Theme.of(context).colorScheme.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          onPressed: _busy || fedToday
              ? null
              : () => _run(() => HerpetarioApi.feedReptile(reptile.id), '${reptile.name} comió hoy 🦎'),
          icon: Icon(fedToday ? Icons.check_circle_rounded : Icons.restaurant_rounded),
          label: Text(fedToday ? 'Ya comió hoy' : 'Alimentar hoy'),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _edit,
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Editar'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: danger, side: BorderSide(color: danger)),
                onPressed: _busy ? null : _confirmDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Eliminar'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
