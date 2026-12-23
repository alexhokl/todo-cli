import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo/l10n/app_localizations.dart';
import 'package:todo/l10n/app_localizations_en.dart';
import 'package:todo/l10n/app_localizations_ja.dart';

/// Every string of [l], keyed by its ARB key. Messages with placeholders are
/// called with `<name>` so a test can check the argument is interpolated.
///
/// Keep in step with `lib/l10n/app_en.arb`: the key-count test below fails
/// when a key is added there but not here.
Map<String, String> _allStrings(AppLocalizations l) => {
  'appTitle': l.appTitle,
  'items': l.items,
  'settings': l.settings,
  'retry': l.retry,
  'noItems': l.noItems,
  'searchItems': l.searchItems,
  'noMatchingItems': l.noMatchingItems,
  'clearSearch': l.clearSearch,
  'active': l.active,
  'completed': l.completed,
  'triaged': l.triaged,
  'untriaged': l.untriaged,
  'timeSensitive': l.timeSensitive,
  'backendConfiguration': l.backendConfiguration,
  'backendServiceUrl': l.backendServiceUrl,
  'enterBackendServiceUrl': l.enterBackendServiceUrl,
  'about': l.about,
  'gitCommit': l.gitCommit,
  'gitCommitCopied': l.gitCommitCopied,
  'copyToClipboard': l.copyToClipboard,
  'labels': l.labels,
  'addLabel': l.addLabel,
  'editLabel': l.editLabel,
  'labelName': l.labelName,
  'labelColour': l.labelColour,
  'enterLabelName': l.enterLabelName,
  'enterLabelColour': l.enterLabelColour,
  'invalidColour': l.invalidColour,
  'confirmDeleteLabel': l.confirmDeleteLabel('<name>'),
  'cancel': l.cancel,
  'delete': l.delete,
  'noLabels': l.noLabels,
  'failedToLoadLabels': l.failedToLoadLabels('<error>'),
  'failedToCreateLabel': l.failedToCreateLabel('<error>'),
  'failedToRenameLabel': l.failedToRenameLabel('<error>'),
  'failedToDeleteLabel': l.failedToDeleteLabel('<error>'),
  'labelCreated': l.labelCreated,
  'labelRenamed': l.labelRenamed,
  'labelDeleted': l.labelDeleted,
  'comments': l.comments,
  'addComment': l.addComment,
  'editComment': l.editComment,
  'commentBody': l.commentBody,
  'enterCommentBody': l.enterCommentBody,
  'noComments': l.noComments,
  'failedToLoadComments': l.failedToLoadComments('<error>'),
  'failedToCreateComment': l.failedToCreateComment('<error>'),
  'failedToUpdateComment': l.failedToUpdateComment('<error>'),
  'failedToDeleteComment': l.failedToDeleteComment('<error>'),
  'commentCreated': l.commentCreated,
  'commentUpdated': l.commentUpdated,
  'commentDeleted': l.commentDeleted,
  'confirmDeleteComment': l.confirmDeleteComment,
  'confirmDeleteItem': l.confirmDeleteItem,
  'itemDeleted': l.itemDeleted,
  'failedToDeleteItem': l.failedToDeleteItem('<error>'),
  'enterCommentBodyError': l.enterCommentBodyError,
  'efforts': l.efforts,
  'addEffort': l.addEffort,
  'editEffort': l.editEffort,
  'effortName': l.effortName,
  'enterEffortName': l.enterEffortName,
  'confirmDeleteEffort': l.confirmDeleteEffort('<name>'),
  'noEfforts': l.noEfforts,
  'failedToLoadEfforts': l.failedToLoadEfforts('<error>'),
  'failedToCreateEffort': l.failedToCreateEffort('<error>'),
  'failedToRenameEffort': l.failedToRenameEffort('<error>'),
  'failedToDeleteEffort': l.failedToDeleteEffort('<error>'),
  'effortCreated': l.effortCreated,
  'effortRenamed': l.effortRenamed,
  'effortDeleted': l.effortDeleted,
  'effortUpdated': l.effortUpdated,
  'failedToSetEffort': l.failedToSetEffort('<error>'),
  'reorderFailed': l.reorderFailed('<error>'),
  'noDescription': l.noDescription,
  'noEffort': l.noEffort,
  'noBlockers': l.noBlockers,
  'noLinkedItems': l.noLinkedItems,
  'notDone': l.notDone,
  'dueDate': l.dueDate,
  'editDueDate': l.editDueDate,
  'clearDueDate': l.clearDueDate,
  'noDueDate': l.noDueDate,
  'dueDateUpdated': l.dueDateUpdated,
  'dueDateCleared': l.dueDateCleared,
  'failedToUpdateDueDate': l.failedToUpdateDueDate('<error>'),
  'calendarEvent': l.calendarEvent,
  'editCalendarEvent': l.editCalendarEvent,
  'clearCalendarEvent': l.clearCalendarEvent,
  'noCalendarEvent': l.noCalendarEvent,
  'calendarEventUrl': l.calendarEventUrl,
  'calendarEventUrlHint': l.calendarEventUrlHint,
  'calendarEventUpdated': l.calendarEventUpdated,
  'calendarEventCleared': l.calendarEventCleared,
  'failedToUpdateCalendarEvent': l.failedToUpdateCalendarEvent('<error>'),
  'githubIssue': l.githubIssue,
  'editGithubIssue': l.editGithubIssue,
  'clearGithubIssue': l.clearGithubIssue,
  'noGithubIssue': l.noGithubIssue,
  'githubIssueUrl': l.githubIssueUrl,
  'githubIssueUrlHint': l.githubIssueUrlHint,
  'githubIssueUpdated': l.githubIssueUpdated,
  'githubIssueCleared': l.githubIssueCleared,
  'failedToUpdateGithubIssue': l.failedToUpdateGithubIssue('<error>'),
  'priority': l.priority,
  'effort': l.effort,
  'blockers': l.blockers,
  'linkedItems': l.linkedItems,
  'addLinkedItems': l.addLinkedItems,
  'selectLinkedItems': l.selectLinkedItems,
  'failedToAddLinks': l.failedToAddLinks('<error>'),
  'idLabel': l.idLabel,
  'descriptionLabel': l.descriptionLabel,
  'copiedToClipboard': l.copiedToClipboard,
  'failedToOpenLink': l.failedToOpenLink('<error>'),
  'removeLabel': l.removeLabel,
  'failedToRemoveLabel': l.failedToRemoveLabel('<error>'),
  'labelAdded': l.labelAdded,
  'failedToAddLabel': l.failedToAddLabel('<error>'),
  'noMoreLabels': l.noMoreLabels,
  'editItem': l.editItem,
  'titleLabel': l.titleLabel,
  'enterTitle': l.enterTitle,
  'titleRequired': l.titleRequired,
  'enterDescription': l.enterDescription,
  'save': l.save,
  'failedToUpdateItem': l.failedToUpdateItem('<error>'),
  'addItem': l.addItem,
  'createItem': l.createItem,
  'failedToCreateItem': l.failedToCreateItem('<error>'),
  'removeBlocker': l.removeBlocker,
  'removeLinkedItem': l.removeLinkedItem,
  'blockerRemoved': l.blockerRemoved,
  'linkedItemRemoved': l.linkedItemRemoved,
  'failedToRemoveBlocker': l.failedToRemoveBlocker('<error>'),
  'enterBlockerDescription': l.enterBlockerDescription,
  'enterBlockerDescriptionError': l.enterBlockerDescriptionError,
  'blockerCreated': l.blockerCreated,
  'failedToCreateBlocker': l.failedToCreateBlocker('<error>'),
  'failedToRemoveLinkedItem': l.failedToRemoveLinkedItem('<error>'),
  'completeItem': l.completeItem,
  'returnToUntriaged': l.returnToUntriaged,
  'itemCompleted': l.itemCompleted,
  'failedToComplete': l.failedToComplete('<error>'),
  'returnedToUntriaged': l.returnedToUntriaged,
  'failedToReturnToUntriaged': l.failedToReturnToUntriaged('<error>'),
  'makeTopPriority': l.makeTopPriority,
  'makeLowPriority': l.makeLowPriority,
  'madeTopPriority': l.madeTopPriority,
  'madeLowPriority': l.madeLowPriority,
  'failedToMakeTopPriority': l.failedToMakeTopPriority('<error>'),
  'failedToMakeLowPriority': l.failedToMakeLowPriority('<error>'),
  'refresh': l.refresh,
  'display': l.display,
  'showLabelsInItemList': l.showLabelsInItemList,
  'showLabelsInItemListDescription': l.showLabelsInItemListDescription,
  'wearPending': l.wearPending,
  'wearPhoneUnreachable': l.wearPhoneUnreachable,
  'wearRefreshFailed': l.wearRefreshFailed,
  'wearUpdatedAt': l.wearUpdatedAt('<time>'),
};

/// Placeholders of each parameterised message, from `app_en.arb`.
const Map<String, List<String>> _placeholders = {
  'confirmDeleteLabel': ['name'],
  'failedToLoadLabels': ['error'],
  'failedToCreateLabel': ['error'],
  'failedToRenameLabel': ['error'],
  'failedToDeleteLabel': ['error'],
  'failedToLoadComments': ['error'],
  'failedToCreateComment': ['error'],
  'failedToUpdateComment': ['error'],
  'failedToDeleteComment': ['error'],
  'failedToDeleteItem': ['error'],
  'confirmDeleteEffort': ['name'],
  'failedToLoadEfforts': ['error'],
  'failedToCreateEffort': ['error'],
  'failedToRenameEffort': ['error'],
  'failedToDeleteEffort': ['error'],
  'failedToSetEffort': ['error'],
  'reorderFailed': ['error'],
  'failedToUpdateDueDate': ['error'],
  'failedToUpdateCalendarEvent': ['error'],
  'failedToUpdateGithubIssue': ['error'],
  'failedToAddLinks': ['error'],
  'failedToOpenLink': ['error'],
  'failedToRemoveLabel': ['error'],
  'failedToAddLabel': ['error'],
  'failedToUpdateItem': ['error'],
  'failedToCreateItem': ['error'],
  'failedToRemoveBlocker': ['error'],
  'failedToCreateBlocker': ['error'],
  'failedToRemoveLinkedItem': ['error'],
  'failedToComplete': ['error'],
  'failedToReturnToUntriaged': ['error'],
  'failedToMakeTopPriority': ['error'],
  'failedToMakeLowPriority': ['error'],
  'wearUpdatedAt': ['time'],
};

/// The message keys of an ARB file, leaving out `@` metadata entries.
Set<String> _arbKeys(String path) {
  final arb = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  return arb.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  final locales = <String, AppLocalizations>{
    'en': AppLocalizationsEn(),
    'ja': AppLocalizationsJa(),
  };

  test('covers every key of the English template', () {
    expect(
      _allStrings(AppLocalizationsEn()).keys.toSet(),
      equals(_arbKeys('lib/l10n/app_en.arb')),
    );
  });

  test('Japanese translates every key of the English template', () {
    expect(
      _arbKeys('lib/l10n/app_ja.arb'),
      equals(_arbKeys('lib/l10n/app_en.arb')),
    );
  });

  for (final MapEntry(key: code, value: l10n) in locales.entries) {
    group(code, () {
      final strings = _allStrings(l10n);

      test('has the locale name', () {
        expect(l10n.localeName, equals(code));
      });

      test('has no empty strings', () {
        final empty = strings.entries
            .where((e) => e.value.trim().isEmpty)
            .map((e) => e.key);
        expect(empty, isEmpty);
      });

      test('interpolates every placeholder', () {
        for (final MapEntry(key: key, value: names) in _placeholders.entries) {
          for (final name in names) {
            expect(strings[key], contains('<$name>'), reason: key);
          }
        }
      });
    });
  }

  test('Japanese differs from English for most strings', () {
    final en = _allStrings(AppLocalizationsEn());
    final ja = _allStrings(AppLocalizationsJa());
    final translated = en.keys.where((k) => en[k] != ja[k]).length;
    // A few strings, such as the app title, are the same in both.
    expect(translated, greaterThan(en.length * 0.9));
  });

  group('delegate', () {
    test('supports English and Japanese only', () {
      const delegate = AppLocalizations.delegate;
      expect(delegate.isSupported(const Locale('en')), isTrue);
      expect(delegate.isSupported(const Locale('ja', 'JP')), isTrue);
      expect(delegate.isSupported(const Locale('fr')), isFalse);
    });

    test('loads the matching translations', () async {
      const delegate = AppLocalizations.delegate;
      expect(
        await delegate.load(const Locale('ja')),
        isA<AppLocalizationsJa>(),
      );
      expect(
        await delegate.load(const Locale('en')),
        isA<AppLocalizationsEn>(),
      );
    });

    test('never reloads', () {
      const delegate = AppLocalizations.delegate;
      expect(delegate.shouldReload(delegate), isFalse);
    });

    test('lookup fails for an unsupported locale', () {
      expect(
        () => lookupAppLocalizations(const Locale('fr')),
        throwsA(isA<FlutterError>()),
      );
    });
  });
}
