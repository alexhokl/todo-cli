import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_helper/format.dart';
import 'package:flutter/services.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:todo/l10n/app_localizations.dart';
import 'package:todo/proto/item.pb.dart';
import 'package:todo/services/item_service.dart';
import 'package:todo/widgets/edit_item_page.dart';
import 'package:todo/widgets/effort_picker.dart';
import 'package:todo/widgets/label_picker.dart';
import 'package:todo/widgets/select_linked_items_page.dart';
import 'package:todo/widgets/status_icon.dart';

/// Read-only details for a single todo item, with an inline comments list.
///
/// The page fetches a fresh [Item] via [ItemService.getItem] so the displayed
/// data reflects the current server state rather than the (possibly stale)
/// snapshot held by [ItemList]. Comments are fetched separately via
/// [ItemService.listComments] (which preloads the author) and rendered
/// inline, newest-first. A text field at the top of the comments section lets
/// the user add a comment without leaving the page.
///
/// When [service] is null the page builds one lazily from the persisted backend
/// configuration (the same seam used by [ItemList] and [CommentsPage]). Tests
/// inject a fake service so they never touch the network or shared
/// preferences.
class ItemDetailPage extends StatefulWidget {
  const ItemDetailPage({
    super.key,
    required this.itemId,
    this.service,
    this.onItemChanged,
  });

  final int itemId;
  final ItemService? service;

  /// Invoked after a successful bottom-bar action (complete, return to
  /// untriaged, make top/low priority) and after a label add/remove so the
  /// parent [ItemList] can reload its current bucket (and refresh the label
  /// chips on the affected row). Not invoked for blocker/comment/effort/link
  /// edits, which do not change the list's bucket or ordering.
  final VoidCallback? onItemChanged;

  @override
  State<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends State<ItemDetailPage> {
  ItemService? _service;
  bool _ownsService = false;
  Item? _item;
  String? _error;
  bool _isLoading = true;

  List<Comment>? _comments;
  bool _commentsLoading = false;
  String? _commentsError;

  final TextEditingController _addController = TextEditingController();
  bool _adding = false;
  String? _addError;

  final TextEditingController _addBlockerController = TextEditingController();
  bool _addingBlocker = false;
  String? _addBlockerError;

  bool _isCompleting = false;
  bool _isPrioritising = false;
  bool _isDeleting = false;
  bool _updatingDueDate = false;
  bool _updatingCalendarEvent = false;
  bool _updatingGithubIssue = false;

  /// All known labels (for the add-label picker), loaded alongside the item.
  List<Label>? _allLabels;
  String? _labelsError;

  /// All known efforts (for the edit-effort picker), loaded alongside the item.
  List<Effort>? _allEfforts;
  String? _effortsError;

  @override
  void initState() {
    super.initState();
    _service = widget.service;
    _ownsService = widget.service == null;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      _service ??= await ItemService.fromSettings();
      final item = await _service!.getItem(widget.itemId);
      setState(() {
        _item = item;
        _isLoading = false;
      });
      // Fetch comments separately so authors are preloaded. A comment-load
      // failure must not blank the whole page.
      unawaited(_loadComments());
      // Fetch the catalogue of known labels for the add-label picker. A
      // load failure here must not blank the page either.
      unawaited(_loadLabels());
      // Fetch the catalogue of known efforts for the edit-effort picker.
      unawaited(_loadEfforts());
    } on ItemException catch (e) {
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load item: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadComments() async {
    setState(() {
      _commentsLoading = true;
      _commentsError = null;
    });
    try {
      final comments = await _service!.listComments(widget.itemId);
      setState(() {
        _comments = comments;
        _commentsLoading = false;
      });
    } on ItemException catch (e) {
      setState(() {
        _commentsError = e.message;
        _commentsLoading = false;
      });
    } catch (e) {
      setState(() {
        _commentsError = 'Failed to load comments: $e';
        _commentsLoading = false;
      });
    }
  }

  /// Loads the catalogue of all known labels for the add-label picker. A
  /// failure is isolated so the rest of the page stays usable; the add-label
  /// button surfaces the error when tapped.
  Future<void> _loadLabels() async {
    setState(() {
      _labelsError = null;
    });
    try {
      final labels = await _service!.listLabels();
      setState(() {
        _allLabels = labels;
      });
    } on ItemException catch (e) {
      setState(() {
        _labelsError = e.message;
      });
    } catch (e) {
      setState(() {
        _labelsError = 'Failed to load labels: $e';
      });
    }
  }

  /// Loads the catalogue of all known efforts for the edit-effort picker. A
  /// failure is isolated so the rest of the page stays usable; the
  /// edit-effort button surfaces the error when tapped.
  Future<void> _loadEfforts() async {
    setState(() {
      _effortsError = null;
    });
    try {
      final efforts = await _service!.listEfforts();
      setState(() {
        _allEfforts = efforts;
      });
    } on ItemException catch (e) {
      setState(() {
        _effortsError = e.message;
      });
    } catch (e) {
      setState(() {
        _effortsError = 'Failed to load efforts: $e';
      });
    }
  }

  Future<void> _onAddComment() async {
    final l10n = AppLocalizations.of(context)!;
    final body = _addController.text.trim();
    if (body.isEmpty) {
      setState(() => _addError = l10n.enterCommentBodyError);
      return;
    }
    setState(() {
      _adding = true;
      _addError = null;
    });
    try {
      await _service!.createComment(itemId: widget.itemId, body: body);
      _addController.clear();
      if (!mounted) return;
      _showSnackbar(l10n.commentCreated);
      await _loadComments();
    } on ItemException catch (e) {
      _handleAddFailure(l10n, e.message);
    } catch (e) {
      _handleAddFailure(l10n, e.toString());
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  void _handleAddFailure(AppLocalizations l10n, String message) {
    setState(() => _adding = false);
    if (!mounted) return;
    setState(() => _addError = l10n.failedToCreateComment(message));
  }

  Future<void> _onAddBlocker() async {
    final l10n = AppLocalizations.of(context)!;
    final description = _addBlockerController.text.trim();
    if (description.isEmpty) {
      setState(() => _addBlockerError = l10n.enterBlockerDescriptionError);
      return;
    }
    setState(() {
      _addingBlocker = true;
      _addBlockerError = null;
    });
    try {
      await _service!.createBlocker(
        itemId: widget.itemId,
        description: description,
      );
      _addBlockerController.clear();
      if (!mounted) return;
      _showSnackbar(l10n.blockerCreated);
      // Blockers come back preloaded on the item, so reload to refresh the
      // canonical list.
      unawaited(_load());
    } on ItemException catch (e) {
      _handleAddBlockerFailure(l10n, e.message);
    } catch (e) {
      _handleAddBlockerFailure(l10n, e.toString());
    } finally {
      if (mounted) setState(() => _addingBlocker = false);
    }
  }

  void _handleAddBlockerFailure(AppLocalizations l10n, String message) {
    setState(() => _addingBlocker = false);
    if (!mounted) return;
    _showSnackbar(l10n.failedToCreateBlocker(message));
  }

  /// Optimistically marks the item as done (or reopens it) via
  /// [ItemService.setItemDone]. On failure a SnackBar is shown and the item
  /// is reloaded to revert the optimistic change. On success a confirmation
  /// SnackBar is shown and the canonical state is refreshed. The server
  /// clears the priority in both directions, so completing a triaged item
  /// and reopening a completed item both land the item in the untriaged
  /// bucket.
  Future<void> _onSetDone(bool done) async {
    final l10n = AppLocalizations.of(context)!;
    // Optimistic: flip the local item's done flag immediately so the bottom
    // button reflects the new state without waiting for the server round-trip.
    final updated = _item!.deepCopy()..done = done;
    setState(() {
      _item = updated;
      _isCompleting = true;
    });
    try {
      await _service!.setItemDone(widget.itemId, done);
      _showSnackbar(done ? l10n.itemCompleted : l10n.returnedToUntriaged);
      // Refresh the canonical state (the server response is authoritative).
      unawaited(_load());
      widget.onItemChanged?.call();
    } on ItemException catch (e) {
      _showSnackbar(
        done
            ? l10n.failedToComplete(e.message)
            : l10n.failedToReturnToUntriaged(e.message),
      );
      await _load();
    } catch (e) {
      _showSnackbar(
        done
            ? l10n.failedToComplete(e.toString())
            : l10n.failedToReturnToUntriaged(e.toString()),
      );
      await _load();
    } finally {
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  /// Triages an untriaged item to the top ([top] = true) or bottom
  /// ([top] = false) of the manual ordering via [ItemService.moveItem]. The
  /// priority is derived by the server, so there is no optimistic local
  /// update -- the canonical state is refreshed on success. On failure an
  /// error SnackBar is shown and the item is reloaded to revert any partial
  /// state.
  Future<void> _onTriage(bool top) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isPrioritising = true);
    try {
      await _service!.moveItem(id: widget.itemId, top: top, bottom: !top);
      _showSnackbar(top ? l10n.madeTopPriority : l10n.madeLowPriority);
      unawaited(_load());
      widget.onItemChanged?.call();
    } on ItemException catch (e) {
      _showSnackbar(
        top
            ? l10n.failedToMakeTopPriority(e.message)
            : l10n.failedToMakeLowPriority(e.message),
      );
      await _load();
    } catch (e) {
      _showSnackbar(
        top
            ? l10n.failedToMakeTopPriority(e.toString())
            : l10n.failedToMakeLowPriority(e.toString()),
      );
      await _load();
    } finally {
      if (mounted) setState(() => _isPrioritising = false);
    }
  }

  /// Prompts the user to confirm deletion of the current item. Only untriaged
  /// items without linked items may be deleted; the server enforces both
  /// guards, so a rejection is surfaced as a SnackBar rather than dismissing
  /// the page.
  Future<void> _confirmDeleteItem() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.confirmDeleteItem),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _deleteItem();
  }

  Future<void> _deleteItem() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isDeleting = true);
    try {
      await _service!.deleteItem(widget.itemId);
      widget.onItemChanged?.call();
      if (mounted) {
        _showSnackbar(l10n.itemDeleted);
        Navigator.of(context).pop(true);
      }
    } on ItemException catch (e) {
      _showSnackbar(l10n.failedToDeleteItem(e.message));
    } catch (e) {
      _showSnackbar(l10n.failedToDeleteItem(e.toString()));
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  void _showSnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  /// Opens the edit page for the item. On return with `true`, reloads the
  /// canonical state so the new title and description render.
  Future<void> _openEdit(BuildContext context, Item item) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditItemPage(
          itemId: widget.itemId,
          initialTitle: item.title,
          initialDescription: item.description,
          service: _service,
        ),
      ),
    );
    if (updated == true && mounted) {
      await _load();
    }
  }

  /// Opens the linked-items selection page. On return with `true`, reloads the
  /// canonical state so the new links render.
  Future<void> _openSelectLinkedItems(BuildContext context, Item item) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SelectLinkedItemsPage(
          itemId: widget.itemId,
          alreadyLinked: item.linkedItems,
          service: _service,
        ),
      ),
    );
    if (updated == true && mounted) {
      await _load();
    }
  }

  @override
  void dispose() {
    _addController.dispose();
    _addBlockerController.dispose();
    if (_ownsService) {
      _service?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    final item = _item!;
    // The bottom action buttons are shown only for triaged (not done, has
    // priority), completed (done), and untriaged (not done, no priority)
    // items. A triaged item shows two stacked, full-width buttons: a green
    // Complete button and an orange Return-to-untriaged button. A done item
    // shows a single orange Return-to-untriaged button. An untriaged item
    // shows a green Make-top-priority button and a grey-green Make-low-priority
    // button. The untriage action reuses setItemDone(id, false); the server
    // clears the priority as a side effect, dropping the item into the
    // untriaged bucket. The triage actions use moveItem with the top/bottom
    // absolute anchors.
    final showComplete = !item.done && item.hasPriority();
    final showReopen = item.done;
    // An untriaged item (not done, no priority) shows two triage buttons
    // instead of the complete / return-to-untriaged buttons.
    final showTriage = !item.done && !item.hasPriority();
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            statusIconFor(item),
            const SizedBox(width: 8),
            Expanded(child: Text(item.title)),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('reload-item-button'),
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: _load,
          ),
          IconButton(
            key: const Key('edit-title-button'),
            icon: const Icon(Icons.edit),
            tooltip: l10n.editItem,
            onPressed: () => _openEdit(context, item),
          ),
        ],
      ),
      bottomNavigationBar: (showComplete || showReopen || showTriage)
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showTriage) ...[
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('make-top-priority-button'),
                        onPressed: _isPrioritising
                            ? null
                            : () => _onTriage(true),
                        icon: const Icon(Icons.arrow_upward),
                        label: Text(l10n.makeTopPriority),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.green,
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('make-low-priority-button'),
                        onPressed: _isPrioritising
                            ? null
                            : () => _onTriage(false),
                        icon: const Icon(Icons.arrow_downward),
                        label: Text(l10n.makeLowPriority),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF8FBC8F),
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('delete-item-button'),
                        onPressed: _isDeleting ? null : _confirmDeleteItem,
                        icon: const Icon(Icons.delete),
                        label: Text(l10n.delete),
                        style: FilledButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error,
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onError,
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                  ],
                  if (showComplete)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('complete-item-button'),
                        onPressed: _isCompleting
                            ? null
                            : () => _onSetDone(true),
                        icon: const Icon(Icons.check),
                        label: Text(l10n.completeItem),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.green,
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                  if (showComplete) const SizedBox(height: 8),
                  if (showReopen || showComplete)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('return-to-untriaged-button'),
                        onPressed: _isCompleting
                            ? null
                            : () => _onSetDone(false),
                        icon: const Icon(Icons.undo),
                        label: Text(l10n.returnToUntriaged),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.orange,
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                ],
              ),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionLabel(context, l10n.idLabel),
          Text('${item.id}'),
          const SizedBox(height: 16),
          if (item.description.isEmpty) ...[
            _sectionLabelWithAction(
              context,
              text: l10n.descriptionLabel,
              icon: Icons.edit,
              tooltip: l10n.editItem,
              buttonKey: const Key('edit-description-button'),
              onPressed: () => _openEdit(context, item),
            ),
            _mutedHint(context, l10n.noDescription),
          ] else
            _MarkdownBlock(
              data: item.description,
              label: l10n.descriptionLabel,
              onCopied: () => _showSnackbar(l10n.copiedToClipboard),
              onEdit: () => _openEdit(context, item),
              onTapLink: _onTapLink,
            ),
          const SizedBox(height: 16),
          _sectionLabelWithAction(
            context,
            text: l10n.dueDate,
            icon: Icons.calendar_today,
            tooltip: l10n.editDueDate,
            buttonKey: const Key('edit-due-date'),
            onPressed: _updatingDueDate ? null : _editDueDate,
          ),
          if (item.hasDueDate())
            Row(
              children: [
                Expanded(child: Text(_formatDate(item.dueDate))),
                _removeButton(
                  key: const ValueKey('clear-due-date'),
                  tooltip: l10n.clearDueDate,
                  onPressed: _updatingDueDate ? null : _clearDueDate,
                ),
              ],
            )
          else
            _mutedHint(context, l10n.noDueDate),
          const SizedBox(height: 16),
          _sectionLabelWithAction(
            context,
            text: l10n.calendarEvent,
            icon: Icons.event,
            tooltip: l10n.editCalendarEvent,
            buttonKey: const Key('edit-calendar-event'),
            onPressed: _updatingCalendarEvent ? null : _editCalendarEvent,
          ),
          if (item.calendarEventUrl.isNotEmpty)
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    key: const Key('calendar-event-link'),
                    onTap: () => _onTapLink(item.calendarEventUrl),
                    child: Text(
                      item.calendarEventUrl,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                _removeButton(
                  key: const ValueKey('clear-calendar-event'),
                  tooltip: l10n.clearCalendarEvent,
                  onPressed: _updatingCalendarEvent
                      ? null
                      : _clearCalendarEvent,
                ),
              ],
            )
          else
            _mutedHint(context, l10n.noCalendarEvent),
          const SizedBox(height: 16),
          _sectionLabelWithAction(
            context,
            text: l10n.githubIssue,
            icon: Icons.edit,
            tooltip: l10n.editGithubIssue,
            buttonKey: const Key('edit-github-issue'),
            onPressed: _updatingGithubIssue ? null : _editGithubIssue,
          ),
          if (item.githubIssueUrl.isNotEmpty)
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    key: const Key('github-issue-link'),
                    onTap: () => _onTapLink(item.githubIssueUrl),
                    child: Text(
                      item.githubIssueUrl,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                _removeButton(
                  key: const ValueKey('clear-github-issue'),
                  tooltip: l10n.clearGithubIssue,
                  onPressed: _updatingGithubIssue ? null : _clearGithubIssue,
                ),
              ],
            )
          else
            _mutedHint(context, l10n.noGithubIssue),
          const SizedBox(height: 16),
          _sectionLabelWithAction(
            context,
            text: l10n.effort,
            icon: Icons.edit,
            tooltip: l10n.editEffort,
            onPressed: _showEffortDialog,
          ),
          if (item.hasEffort() && item.effort.name.isNotEmpty)
            Text(item.effort.name)
          else
            _mutedHint(context, l10n.noEffort),
          const SizedBox(height: 16),
          _sectionLabelWithAction(
            context,
            text: l10n.labels,
            icon: Icons.add,
            tooltip: l10n.addLabel,
            onPressed: _showAddLabelDialog,
          ),
          if (item.labels.isEmpty)
            _mutedHint(context, l10n.noLabels)
          else
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [for (final label in item.labels) _labelChip(label)],
            ),
          const SizedBox(height: 16),
          _sectionLabel(context, l10n.blockers),
          if (item.blockers.isEmpty)
            _mutedHint(context, l10n.noBlockers)
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final blocker in item.blockers)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.block, size: 18),
                        const SizedBox(width: 6),
                        Expanded(child: Text(blocker.description)),
                        _removeButton(
                          key: ValueKey('remove-blocker-${blocker.id}'),
                          tooltip: l10n.removeBlocker,
                          onPressed: () => _removeBlocker(blocker),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 8),
          // Inline add field at the bottom of the blockers section, mirroring
          // the comments add field. Keyed so tests can target it unambiguously.
          TextField(
            key: const Key('add-blocker-field'),
            controller: _addBlockerController,
            decoration: InputDecoration(
              hintText: l10n.enterBlockerDescription,
              errorText: _addBlockerError,
              border: const OutlineInputBorder(),
              isDense: true,
              suffixIcon: IconButton(
                icon: const Icon(Icons.send),
                onPressed: _addingBlocker ? null : _onAddBlocker,
              ),
            ),
            textCapitalization: TextCapitalization.sentences,
            maxLines: null,
            minLines: 1,
            keyboardType: TextInputType.multiline,
            enabled: !_addingBlocker,
          ),
          const SizedBox(height: 16),
          _sectionLabelWithAction(
            context,
            text: l10n.linkedItems,
            icon: Icons.add,
            tooltip: l10n.addLinkedItems,
            onPressed: () => _openSelectLinkedItems(context, item),
          ),
          if (item.linkedItems.isEmpty)
            _mutedHint(context, l10n.noLinkedItems)
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final linked in item.linkedItems)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        statusIconFor(linked),
                        const SizedBox(width: 8),
                        Expanded(child: Text(linked.title)),
                        _removeButton(
                          key: ValueKey('remove-link-${linked.id}'),
                          tooltip: l10n.removeLinkedItem,
                          onPressed: () => _removeLinkedItem(linked),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 24),
          _buildCommentsSection(context, l10n),
        ],
      ),
    );
  }

  Widget _buildCommentsSection(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(context, l10n.comments),
        // Inline add field at the top of the section. Keyed so tests can
        // target it unambiguously alongside the add-blocker field.
        TextField(
          key: const Key('add-comment-field'),
          controller: _addController,
          decoration: InputDecoration(
            hintText: l10n.enterCommentBody,
            errorText: _addError,
            border: const OutlineInputBorder(),
            isDense: true,
            suffixIcon: IconButton(
              icon: const Icon(Icons.send),
              onPressed: _adding ? null : _onAddComment,
            ),
          ),
          textCapitalization: TextCapitalization.sentences,
          maxLines: null,
          minLines: 1,
          keyboardType: TextInputType.multiline,
          enabled: !_adding,
        ),
        if (_adding)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Center(child: SizedBox()),
          ),
        const SizedBox(height: 12),
        if (_commentsLoading)
          const Center(child: CircularProgressIndicator())
        else if (_commentsError != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _commentsError!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _loadComments,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
            ],
          )
        else
          ..._buildCommentList(context, l10n),
      ],
    );
  }

  List<Widget> _buildCommentList(BuildContext context, AppLocalizations l10n) {
    final comments = _comments ?? const <Comment>[];
    if (comments.isEmpty) {
      return [_mutedHint(context, l10n.noComments)];
    }
    final sorted = List<Comment>.from(comments)
      ..sort((a, b) {
        final cmp = b.createdAt.seconds.compareTo(a.createdAt.seconds);
        if (cmp != 0) return cmp;
        if (b.createdAt.nanos != a.createdAt.nanos) {
          return b.createdAt.nanos.compareTo(a.createdAt.nanos);
        }
        return b.id.compareTo(a.id);
      });
    return [for (final comment in sorted) _commentCard(context, l10n, comment)];
  }

  Widget _commentCard(
    BuildContext context,
    AppLocalizations l10n,
    Comment comment,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _MarkdownBlock(data: comment.body, onTapLink: _onTapLink),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _formatAuthorLine(comment),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, size: 18),
                  tooltip: l10n.copyToClipboard,
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: comment.body));
                    _showSnackbar(l10n.copiedToClipboard);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _sectionLabelWithAction(
    BuildContext context, {
    required String text,
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    Key? buttonKey,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          IconButton(
            key: buttonKey,
            icon: Icon(icon, size: 24),
            tooltip: tooltip,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }

  Widget _mutedHint(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
        fontStyle: FontStyle.italic,
      ),
    );
  }

  Widget _labelChip(Label label) =>
      labelChip(context, label, onDeleted: () => _removeLabel(label));

  /// Optimistically removes [label] from the item, then detaches it on the
  /// server via [ItemService.updateItemLabels]. On failure a SnackBar is
  /// shown and the item is reloaded to revert the optimistic change.
  Future<void> _removeLabel(Label label) async {
    final l10n = AppLocalizations.of(context)!;
    final previous = _item;
    // Optimistic: drop the label from the local item immediately so the
    // chip vanishes without waiting for the server round-trip.
    final updated = previous!.deepCopy()
      ..labels.removeWhere((l) => l.id == label.id);
    setState(() => _item = updated);
    try {
      await _service!.updateItemLabels(id: widget.itemId, remove: [label.name]);
      // Notify the parent list so the row's label chips refresh.
      widget.onItemChanged?.call();
    } on ItemException catch (e) {
      _showSnackbar(l10n.failedToRemoveLabel(e.message));
      await _load();
    } catch (e) {
      _showSnackbar(l10n.failedToRemoveLabel(e.toString()));
      await _load();
    }
  }

  /// Optimistically removes [blocker] from the item, then deletes it on the
  /// server via [ItemService.deleteBlocker]. On failure a SnackBar is shown
  /// and the item is reloaded to revert the optimistic change. On success a
  /// confirmation SnackBar is shown and the item is reloaded to reflect the
  /// canonical state.
  Future<void> _removeBlocker(Blocker blocker) async {
    final l10n = AppLocalizations.of(context)!;
    final previous = _item;
    // Optimistic: drop the blocker from the local item immediately so the
    // row vanishes without waiting for the server round-trip.
    final updated = previous!.deepCopy()
      ..blockers.removeWhere((b) => b.id == blocker.id);
    setState(() => _item = updated);
    try {
      await _service!.deleteBlocker(id: blocker.id);
      _showSnackbar(l10n.blockerRemoved);
      // Refresh the canonical state (the server returns Empty, so a reload is
      // required to confirm the deletion persisted).
      unawaited(_load());
    } on ItemException catch (e) {
      _showSnackbar(l10n.failedToRemoveBlocker(e.message));
      await _load();
    } catch (e) {
      _showSnackbar(l10n.failedToRemoveBlocker(e.toString()));
      await _load();
    }
  }

  /// Optimistically removes [linked] from the item, then detaches it on the
  /// server via [ItemService.updateItemLinks] (symmetric: also unlinks the
  /// peer). On failure a SnackBar is shown and the item is reloaded to revert
  /// the optimistic change. On success a confirmation SnackBar is shown and
  /// the canonical state is refreshed.
  Future<void> _removeLinkedItem(Item linked) async {
    final l10n = AppLocalizations.of(context)!;
    final previous = _item;
    // Optimistic: drop the linked item from the local item immediately so the
    // row vanishes without waiting for the server round-trip.
    final updated = previous!.deepCopy()
      ..linkedItems.removeWhere((i) => i.id == linked.id);
    setState(() => _item = updated);
    try {
      await _service!.updateItemLinks(id: widget.itemId, remove: [linked.id]);
      _showSnackbar(l10n.linkedItemRemoved);
      // Refresh the canonical state and the candidate list.
      unawaited(_load());
    } on ItemException catch (e) {
      _showSnackbar(l10n.failedToRemoveLinkedItem(e.message));
      await _load();
    } catch (e) {
      _showSnackbar(l10n.failedToRemoveLinkedItem(e.toString()));
      await _load();
    }
  }

  /// A compact delete affordance used on blocker and linked-item rows. Uses a
  /// [Key] per row so tests can target a specific row's remove button without
  /// ambiguity from the label chips' [Icons.close] delete icons.
  Widget _removeButton({
    required Key key,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        key: key,
        icon: const Icon(Icons.close, size: 18),
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  /// Opens a dialog listing known labels not already attached to the item.
  /// Selecting a label attaches it via [ItemService.updateItemLabels]. The
  /// label catalogue is loaded lazily if the initial fetch failed.
  Future<void> _showAddLabelDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showLabelPickerDialog(
      context,
      ensureCatalogue: _ensureLabelCatalogue,
      excludedNames:
          _item?.labels.map((l) => l.name).toSet() ?? const <String>{},
    );
    if (result.aborted) {
      _showSnackbar(l10n.failedToAddLabel(result.error!));
      return;
    }
    if (result.label == null || !mounted) return;
    await _addLabel(result.label!);
  }

  /// Returns the current label catalogue, reloading it lazily when the
  /// initial fetch failed (so the user can retry by tapping the button
  /// again). Used by [showLabelPickerDialog] as its [ensureCatalogue]
  /// callback.
  Future<LabelCatalogue> _ensureLabelCatalogue() async {
    if (_allLabels == null || _labelsError != null) {
      await _loadLabels();
    }
    return LabelCatalogue(labels: _allLabels, error: _labelsError);
  }

  /// Optimistically attaches [label] to the item, then adds it on the server
  /// via [ItemService.updateItemLabels]. On failure a SnackBar is shown and
  /// the item is reloaded to revert the optimistic change.
  Future<void> _addLabel(Label label) async {
    final l10n = AppLocalizations.of(context)!;
    // Optimistic: append the label to the local item so the chip appears
    // immediately.
    final updated = _item!.deepCopy()..labels.add(label);
    setState(() => _item = updated);
    try {
      await _service!.updateItemLabels(id: widget.itemId, add: [label.name]);
      _showSnackbar(l10n.labelAdded);
      // Notify the parent list so the row's label chips refresh.
      widget.onItemChanged?.call();
      // Refresh the canonical state and the candidate list.
      unawaited(_load());
      unawaited(_loadLabels());
    } on ItemException catch (e) {
      _showSnackbar(l10n.failedToAddLabel(e.message));
      await _load();
    } catch (e) {
      _showSnackbar(l10n.failedToAddLabel(e.toString()));
      await _load();
    }
  }

  /// Opens a dialog listing "No effort" plus every known effort and, on
  /// selection, sets (or clears) the item's effort via [ItemService.setEffort].
  /// The effort catalogue is loaded lazily if the initial fetch failed.
  Future<void> _showEffortDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showEffortPickerDialog(
      context,
      ensureCatalogue: _ensureEffortCatalogue,
    );
    if (result.aborted) {
      _showSnackbar(l10n.failedToSetEffort(result.error!));
      return;
    }
    if (result.dismissed || !mounted) return;
    await _setEffort(result.name!);
  }

  /// Returns the current effort catalogue, reloading it lazily when the
  /// initial fetch failed (so the user can retry by tapping the button
  /// again). Used by [showEffortPickerDialog] as its [ensureCatalogue]
  /// callback.
  Future<EffortCatalogue> _ensureEffortCatalogue() async {
    if (_allEfforts == null || _effortsError != null) {
      await _loadEfforts();
    }
    return EffortCatalogue(efforts: _allEfforts, error: _effortsError);
  }

  /// Optimistically sets (or clears) the item's effort, then persists it via
  /// [ItemService.setEffort]. An empty [name] clears the effort. On failure a
  /// SnackBar is shown and the item is reloaded to revert the optimistic
  /// change.
  Future<void> _setEffort(String name) async {
    final l10n = AppLocalizations.of(context)!;
    // Optimistic: update the local item so the section reflects the change
    // immediately.
    final updated = _item!.deepCopy();
    if (name.isEmpty) {
      updated.clearEffort();
    } else {
      final match = _allEfforts?.firstWhere(
        (e) => e.name == name,
        orElse: () => Effort(name: name),
      );
      if (match != null) updated.effort = match;
    }
    setState(() => _item = updated);
    try {
      await _service!.setEffort(id: widget.itemId, effort: name);
      _showSnackbar(l10n.effortUpdated);
      // Refresh the canonical state and the catalogue.
      unawaited(_load());
      unawaited(_loadEfforts());
    } on ItemException catch (e) {
      _showSnackbar(l10n.failedToSetEffort(e.message));
      await _load();
    } catch (e) {
      _showSnackbar(l10n.failedToSetEffort(e.toString()));
      await _load();
    }
  }

  /// Opens the Material date picker and, on selection, sets the item's due
  /// date via [ItemService.updateItemDueDate]. The time portion is normalised
  /// to 00:00 local so the stored value is date-only. On failure a SnackBar is
  /// shown and the item is reloaded to revert the optimistic change.
  Future<void> _editDueDate() async {
    final l10n = AppLocalizations.of(context)!;
    final item = _item;
    if (item == null) return;
    final now = DateTime.now();
    final initial = item.hasDueDate()
        ? item.dueDate.toDateTime().toLocal()
        : now;
    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected == null || !mounted) return;
    // Normalise to date-only (00:00 local).
    final normalised = DateTime(selected.year, selected.month, selected.day);
    setState(() {
      _updatingDueDate = true;
      _item = item.deepCopy()..dueDate = Timestamp.fromDateTime(normalised);
    });
    try {
      await _service!.updateItemDueDate(id: widget.itemId, dueDate: normalised);
      _showSnackbar(l10n.dueDateUpdated);
      // Notify the parent list so the row's due-date icon refreshes.
      widget.onItemChanged?.call();
      unawaited(_load());
    } on ItemException catch (e) {
      _showSnackbar(l10n.failedToUpdateDueDate(e.message));
      await _load();
    } catch (e) {
      _showSnackbar(l10n.failedToUpdateDueDate(e.toString()));
      await _load();
    } finally {
      if (mounted) setState(() => _updatingDueDate = false);
    }
  }

  /// Clears the item's due date via [ItemService.updateItemDueDate] (passing
  /// null). On failure a SnackBar is shown and the item is reloaded to revert
  /// the optimistic change.
  Future<void> _clearDueDate() async {
    final l10n = AppLocalizations.of(context)!;
    final item = _item;
    if (item == null) return;
    setState(() {
      _updatingDueDate = true;
      _item = item.deepCopy()..clearDueDate();
    });
    try {
      await _service!.updateItemDueDate(id: widget.itemId, dueDate: null);
      _showSnackbar(l10n.dueDateCleared);
      widget.onItemChanged?.call();
      unawaited(_load());
    } on ItemException catch (e) {
      _showSnackbar(l10n.failedToUpdateDueDate(e.message));
      await _load();
    } catch (e) {
      _showSnackbar(l10n.failedToUpdateDueDate(e.toString()));
      await _load();
    } finally {
      if (mounted) setState(() => _updatingDueDate = false);
    }
  }

  /// Opens a dialog to enter the link to the item's Google Calendar event and
  /// saves it via [ItemService.updateItemCalendarEvent]. The page is not
  /// updated optimistically because the server may reject the link; an
  /// empty entry clears it. Failures are shown in a SnackBar.
  Future<void> _editCalendarEvent() async {
    final l10n = AppLocalizations.of(context)!;
    final item = _item;
    if (item == null) return;
    final entered = await showDialog<String>(
      context: context,
      builder: (_) => _UrlDialog(
        initialUrl: item.calendarEventUrl,
        title: l10n.editCalendarEvent,
        label: l10n.calendarEventUrl,
        hint: l10n.calendarEventUrlHint,
        fieldKey: const Key('calendar-event-field'),
        saveKey: const Key('save-calendar-event'),
      ),
    );
    if (entered == null || !mounted) return;
    if (entered == item.calendarEventUrl) return;
    setState(() => _updatingCalendarEvent = true);
    try {
      final updated = await _service!.updateItemCalendarEvent(
        id: widget.itemId,
        url: entered,
      );
      if (mounted) setState(() => _item = updated);
      _showSnackbar(
        entered.isEmpty ? l10n.calendarEventCleared : l10n.calendarEventUpdated,
      );
      widget.onItemChanged?.call();
      unawaited(_load());
    } on ItemException catch (e) {
      _showSnackbar(l10n.failedToUpdateCalendarEvent(e.message));
    } catch (e) {
      _showSnackbar(l10n.failedToUpdateCalendarEvent(e.toString()));
    } finally {
      if (mounted) setState(() => _updatingCalendarEvent = false);
    }
  }

  /// Clears the link to the item's Google Calendar event via
  /// [ItemService.updateItemCalendarEvent]. On failure a SnackBar is shown and
  /// the item is reloaded to revert the optimistic change.
  Future<void> _clearCalendarEvent() async {
    final l10n = AppLocalizations.of(context)!;
    final item = _item;
    if (item == null) return;
    setState(() {
      _updatingCalendarEvent = true;
      _item = item.deepCopy()..calendarEventUrl = '';
    });
    try {
      await _service!.updateItemCalendarEvent(id: widget.itemId);
      _showSnackbar(l10n.calendarEventCleared);
      widget.onItemChanged?.call();
      unawaited(_load());
    } on ItemException catch (e) {
      _showSnackbar(l10n.failedToUpdateCalendarEvent(e.message));
      await _load();
    } catch (e) {
      _showSnackbar(l10n.failedToUpdateCalendarEvent(e.toString()));
      await _load();
    } finally {
      if (mounted) setState(() => _updatingCalendarEvent = false);
    }
  }

  /// Opens a dialog to enter the link to the item's GitHub issue and saves it
  /// via [ItemService.updateItemGithubIssue]. The page is not updated
  /// optimistically because the server may reject the link; an empty entry
  /// clears it. Failures are shown in a SnackBar.
  Future<void> _editGithubIssue() async {
    final l10n = AppLocalizations.of(context)!;
    final item = _item;
    if (item == null) return;
    final entered = await showDialog<String>(
      context: context,
      builder: (_) => _UrlDialog(
        initialUrl: item.githubIssueUrl,
        title: l10n.editGithubIssue,
        label: l10n.githubIssueUrl,
        hint: l10n.githubIssueUrlHint,
        fieldKey: const Key('github-issue-field'),
        saveKey: const Key('save-github-issue'),
      ),
    );
    if (entered == null || !mounted) return;
    if (entered == item.githubIssueUrl) return;
    setState(() => _updatingGithubIssue = true);
    try {
      final updated = await _service!.updateItemGithubIssue(
        id: widget.itemId,
        url: entered,
      );
      if (mounted) setState(() => _item = updated);
      _showSnackbar(
        entered.isEmpty ? l10n.githubIssueCleared : l10n.githubIssueUpdated,
      );
      widget.onItemChanged?.call();
      unawaited(_load());
    } on ItemException catch (e) {
      _showSnackbar(l10n.failedToUpdateGithubIssue(e.message));
    } catch (e) {
      _showSnackbar(l10n.failedToUpdateGithubIssue(e.toString()));
    } finally {
      if (mounted) setState(() => _updatingGithubIssue = false);
    }
  }

  /// Clears the link to the item's GitHub issue via
  /// [ItemService.updateItemGithubIssue]. On failure a SnackBar is shown and
  /// the item is reloaded to revert the optimistic change.
  Future<void> _clearGithubIssue() async {
    final l10n = AppLocalizations.of(context)!;
    final item = _item;
    if (item == null) return;
    setState(() {
      _updatingGithubIssue = true;
      _item = item.deepCopy()..githubIssueUrl = '';
    });
    try {
      await _service!.updateItemGithubIssue(id: widget.itemId);
      _showSnackbar(l10n.githubIssueCleared);
      widget.onItemChanged?.call();
      unawaited(_load());
    } on ItemException catch (e) {
      _showSnackbar(l10n.failedToUpdateGithubIssue(e.message));
      await _load();
    } catch (e) {
      _showSnackbar(l10n.failedToUpdateGithubIssue(e.toString()));
      await _load();
    } finally {
      if (mounted) setState(() => _updatingGithubIssue = false);
    }
  }

  /// Formats a [Timestamp] as a date-only string (`yyyy-MM-dd`) in local time.
  String _formatDate(Timestamp ts) {
    return formatIsoDate(ts.toDateTime().toLocal());
  }

  String _formatAuthorLine(Comment comment) {
    final author = comment.author.isEmpty ? '-' : comment.author;
    if (comment.hasCreatedAt()) {
      final ts = comment.createdAt.toDateTime().toLocal();
      return '$author · ${formatDateTime(ts)}';
    }
    return author;
  }

  /// Opens a markdown link in the system browser. Failures (bad URI or a
  /// rejected launch) are surfaced as a SnackBar rather than crashing.
  Future<void> _onTapLink(String href) async {
    final l10n = AppLocalizations.of(context)!;
    if (href.isEmpty) {
      _showSnackbar(l10n.failedToOpenLink('empty link'));
      return;
    }
    final uri = Uri.tryParse(href);
    if (uri == null) {
      _showSnackbar(l10n.failedToOpenLink('invalid url'));
      return;
    }
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
      if (!launched) {
        _showSnackbar(l10n.failedToOpenLink('not launched'));
      }
    } catch (e) {
      _showSnackbar(l10n.failedToOpenLink(e.toString()));
    }
  }
}

/// Renders a markdown block (description or comment body). The rendered
/// text is non-selectable. Links are forwarded to the page's [onTapLink]
/// handler. When [label] and [onCopied] are both provided, a header row is
/// rendered above the body with the label on the left and a copy-to-clipboard
/// button on the right (used for the description section); otherwise no
/// header/button is rendered here (used for comments, whose copy button is
/// rendered inline with the author line instead). When [onEdit] is provided an
/// edit button is rendered next to the copy button.
class _MarkdownBlock extends StatelessWidget {
  const _MarkdownBlock({
    required this.data,
    required this.onTapLink,
    this.label,
    this.onCopied,
    this.onEdit,
  });

  final String data;
  final String? label;
  final VoidCallback? onCopied;
  final VoidCallback? onEdit;
  final void Function(String href) onTapLink;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final label = this.label;
    final onCopied = this.onCopied;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null && onCopied != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 18),
                tooltip: l10n.copyToClipboard,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: data));
                  onCopied();
                },
              ),
              if (onEdit != null)
                IconButton(
                  key: const Key('edit-description-button'),
                  icon: const Icon(Icons.edit, size: 18),
                  tooltip: l10n.editItem,
                  onPressed: onEdit,
                ),
            ],
          ),
        // The theme gpt_markdown derives from the app theme, without its
        // divider line under top-level headings.
        GptMarkdownTheme(
          gptThemeData: GptMarkdownTheme.of(
            context,
          ).copyWith(autoAddDividerLineAfterH1: false),
          child: GptMarkdown(
            data,
            style: theme.textTheme.bodyMedium,
            onLinkTap: (url, _) => onTapLink(url),
          ),
        ),
      ],
    );
  }
}

/// Dialog with a single text field for a link, such as a Google Calendar
/// event or a GitHub issue. Pops with the trimmed text on save (empty clears
/// the link) or null on cancel. The server validates the link, so no
/// client-side check is made.
class _UrlDialog extends StatefulWidget {
  const _UrlDialog({
    required this.initialUrl,
    required this.title,
    required this.label,
    required this.hint,
    required this.fieldKey,
    required this.saveKey,
  });

  final String initialUrl;
  final String title;
  final String label;
  final String hint;
  final Key fieldKey;
  final Key saveKey;

  @override
  State<_UrlDialog> createState() => _UrlDialogState();
}

class _UrlDialogState extends State<_UrlDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialUrl,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_controller.text.trim());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: widget.fieldKey,
        controller: _controller,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          border: const OutlineInputBorder(),
        ),
        keyboardType: TextInputType.url,
        autocorrect: false,
        autofocus: true,
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: widget.saveKey,
          onPressed: _submit,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
