import 'package:flutter_helper/grpc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo/l10n/app_localizations.dart';
import 'package:todo/services/wear_item_service.dart';
import 'package:todo/wear/wear_app.dart';

/// Creates an item from a title. The Wear OS keyboard offers both voice and
/// typing. Saving only queues the item on the watch, so it works without the
/// phone; the page pops with `true` once the item is queued.
class WearCreatePage extends StatefulWidget {
  const WearCreatePage({super.key, required this.service});

  final WearItemService service;

  @override
  State<WearCreatePage> createState() => _WearCreatePageState();
}

class _WearCreatePageState extends State<WearCreatePage> {
  final TextEditingController _title = TextEditingController();
  bool _saving = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.service.createItem(title);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = e;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final canSave = _title.text.trim().isNotEmpty && !_saving;
    return Scaffold(
      backgroundColor: Colors.black,
      body: ListView(
        padding: roundScreenPadding(context),
        children: [
          TextField(
            controller: _title,
            autofocus: true,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l10n.enterTitle),
            onSubmitted: (_) => _save(),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.failedToCreateItem(describeError(_error!)),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          const SizedBox(height: 8),
          Center(
            child: IconButton.filled(
              icon: const Icon(Icons.check),
              tooltip: l10n.save,
              onPressed: canSave ? _save : null,
            ),
          ),
        ],
      ),
    );
  }
}
