// This is a generated file - do not edit.
//
// Generated from proto/item.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart'
    as $2;

import 'item.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'item.pbenum.dart';

/// Label is a tag that can be attached to any number of items. Names are
/// normalised to lower case with surrounding whitespace removed.
class Label extends $pb.GeneratedMessage {
  factory Label({
    $core.int? id,
    $core.String? name,
    $core.String? colour,
  }) {
    final result = Label._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (colour != null) result.colour = colour;
    return result;
  }

  Label._();

  factory Label.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Label()..mergeFromBuffer(data, registry);
  factory Label.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Label()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Label',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: Label.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'colour')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Label clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Label copyWith(void Function(Label) updates) =>
      super.copyWith((message) => updates(message as Label)) as Label;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Label() / Label.new instead')
  static Label create() => Label._();
  static $pb.GeneratedMessage $_createMessage() => Label._();
  @$core.override
  Label createEmptyInstance() => Label._();
  @$core.pragma('dart2js:noInline')
  static Label getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Label>(Label.$_createMessage);
  static Label? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get colour => $_getSZ(2);
  @$pb.TagNumber(3)
  set colour($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasColour() => $_has(2);
  @$pb.TagNumber(3)
  void clearColour() => $_clearField(3);
}

/// Effort is a per-user named level of effort (e.g. "low", "medium", "high").
/// An item carries at most one effort. Names are normalised like labels.
class Effort extends $pb.GeneratedMessage {
  factory Effort({
    $core.int? id,
    $core.String? name,
  }) {
    final result = Effort._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    return result;
  }

  Effort._();

  factory Effort.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Effort()..mergeFromBuffer(data, registry);
  factory Effort.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Effort()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Effort',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: Effort.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Effort clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Effort copyWith(void Function(Effort) updates) =>
      super.copyWith((message) => updates(message as Effort)) as Effort;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Effort() / Effort.new instead')
  static Effort create() => Effort._();
  static $pb.GeneratedMessage $_createMessage() => Effort._();
  @$core.override
  Effort createEmptyInstance() => Effort._();
  @$core.pragma('dart2js:noInline')
  static Effort getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Effort>(Effort.$_createMessage);
  static Effort? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);
}

/// Blocker is a free-form description of a single blocking reason on an item.
/// An item can carry several blockers. The description is stored verbatim: no
/// normalisation is applied and duplicates are allowed.
class Blocker extends $pb.GeneratedMessage {
  factory Blocker({
    $core.int? id,
    $core.String? description,
  }) {
    final result = Blocker._();
    if (id != null) result.id = id;
    if (description != null) result.description = description;
    return result;
  }

  Blocker._();

  factory Blocker.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Blocker()..mergeFromBuffer(data, registry);
  factory Blocker.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Blocker()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Blocker',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: Blocker.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'description')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Blocker clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Blocker copyWith(void Function(Blocker) updates) =>
      super.copyWith((message) => updates(message as Blocker)) as Blocker;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Blocker() / Blocker.new instead')
  static Blocker create() => Blocker._();
  static $pb.GeneratedMessage $_createMessage() => Blocker._();
  @$core.override
  Blocker createEmptyInstance() => Blocker._();
  @$core.pragma('dart2js:noInline')
  static Blocker getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Blocker>(Blocker.$_createMessage);
  static Blocker? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get description => $_getSZ(1);
  @$pb.TagNumber(2)
  set description($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDescription() => $_has(1);
  @$pb.TagNumber(2)
  void clearDescription() => $_clearField(2);
}

/// Comment is a single remark attached to an item. An item can carry several
/// comments, ordered by creation. The body is stored verbatim: no
/// normalisation is applied. The author is the username of the user that
/// created the comment.
class Comment extends $pb.GeneratedMessage {
  factory Comment({
    $core.int? id,
    $core.String? body,
    $2.Timestamp? createdAt,
    $core.String? author,
  }) {
    final result = Comment._();
    if (id != null) result.id = id;
    if (body != null) result.body = body;
    if (createdAt != null) result.createdAt = createdAt;
    if (author != null) result.author = author;
    return result;
  }

  Comment._();

  factory Comment.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Comment()..mergeFromBuffer(data, registry);
  factory Comment.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Comment()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Comment',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: Comment.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..aOM<$2.Timestamp>(3, _omitFieldNames ? '' : 'createdAt',
        subBuilder: $2.Timestamp.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'author')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Comment clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Comment copyWith(void Function(Comment) updates) =>
      super.copyWith((message) => updates(message as Comment)) as Comment;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Comment() / Comment.new instead')
  static Comment create() => Comment._();
  static $pb.GeneratedMessage $_createMessage() => Comment._();
  @$core.override
  Comment createEmptyInstance() => Comment._();
  @$core.pragma('dart2js:noInline')
  static Comment getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Comment>(Comment.$_createMessage);
  static Comment? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);

  @$pb.TagNumber(3)
  $2.Timestamp get createdAt => $_getN(2);
  @$pb.TagNumber(3)
  set createdAt($2.Timestamp value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasCreatedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreatedAt() => $_clearField(3);
  @$pb.TagNumber(3)
  $2.Timestamp ensureCreatedAt() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.String get author => $_getSZ(3);
  @$pb.TagNumber(4)
  set author($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAuthor() => $_has(3);
  @$pb.TagNumber(4)
  void clearAuthor() => $_clearField(4);
}

/// Item is a single todo item.
class Item extends $pb.GeneratedMessage {
  factory Item({
    $core.int? id,
    $core.String? title,
    $core.String? description,
    $core.bool? done,
    $2.Timestamp? dueDate,
    $core.int? listId,
    $core.double? priority,
    $core.Iterable<Label>? labels,
    Effort? effort,
    $core.Iterable<Blocker>? blockers,
    $core.Iterable<Item>? linkedItems,
    $core.Iterable<Comment>? comments,
    $core.String? calendarEventUrl,
    $core.String? githubIssueUrl,
  }) {
    final result = Item._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (done != null) result.done = done;
    if (dueDate != null) result.dueDate = dueDate;
    if (listId != null) result.listId = listId;
    if (priority != null) result.priority = priority;
    if (labels != null) result.labels.addAll(labels);
    if (effort != null) result.effort = effort;
    if (blockers != null) result.blockers.addAll(blockers);
    if (linkedItems != null) result.linkedItems.addAll(linkedItems);
    if (comments != null) result.comments.addAll(comments);
    if (calendarEventUrl != null) result.calendarEventUrl = calendarEventUrl;
    if (githubIssueUrl != null) result.githubIssueUrl = githubIssueUrl;
    return result;
  }

  Item._();

  factory Item.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Item()..mergeFromBuffer(data, registry);
  factory Item.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Item()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Item',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: Item.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aOB(4, _omitFieldNames ? '' : 'done')
    ..aOM<$2.Timestamp>(5, _omitFieldNames ? '' : 'dueDate',
        subBuilder: $2.Timestamp.$_createMessage)
    ..aI(6, _omitFieldNames ? '' : 'listId', fieldType: $pb.PbFieldType.OU3)
    ..aD(7, _omitFieldNames ? '' : 'priority')
    ..pPM<Label>(8, _omitFieldNames ? '' : 'labels',
        subBuilder: Label.$_createMessage)
    ..aOM<Effort>(9, _omitFieldNames ? '' : 'effort',
        subBuilder: Effort.$_createMessage)
    ..pPM<Blocker>(10, _omitFieldNames ? '' : 'blockers',
        subBuilder: Blocker.$_createMessage)
    ..pPM<Item>(11, _omitFieldNames ? '' : 'linkedItems',
        subBuilder: Item.$_createMessage)
    ..pPM<Comment>(12, _omitFieldNames ? '' : 'comments',
        subBuilder: Comment.$_createMessage)
    ..aOS(13, _omitFieldNames ? '' : 'calendarEventUrl')
    ..aOS(14, _omitFieldNames ? '' : 'githubIssueUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Item clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Item copyWith(void Function(Item) updates) =>
      super.copyWith((message) => updates(message as Item)) as Item;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Item() / Item.new instead')
  static Item create() => Item._();
  static $pb.GeneratedMessage $_createMessage() => Item._();
  @$core.override
  Item createEmptyInstance() => Item._();
  @$core.pragma('dart2js:noInline')
  static Item getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Item>(Item.$_createMessage);
  static Item? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get done => $_getBF(3);
  @$pb.TagNumber(4)
  set done($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDone() => $_has(3);
  @$pb.TagNumber(4)
  void clearDone() => $_clearField(4);

  @$pb.TagNumber(5)
  $2.Timestamp get dueDate => $_getN(4);
  @$pb.TagNumber(5)
  set dueDate($2.Timestamp value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasDueDate() => $_has(4);
  @$pb.TagNumber(5)
  void clearDueDate() => $_clearField(5);
  @$pb.TagNumber(5)
  $2.Timestamp ensureDueDate() => $_ensure(4);

  @$pb.TagNumber(6)
  $core.int get listId => $_getIZ(5);
  @$pb.TagNumber(6)
  set listId($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasListId() => $_has(5);
  @$pb.TagNumber(6)
  void clearListId() => $_clearField(6);

  /// priority is the manual ordering rank. Higher values sort first. It is set
  /// only while done is false and the item has been triaged; untriaged items
  /// carry no priority and are excluded from the default listing.
  @$pb.TagNumber(7)
  $core.double get priority => $_getN(6);
  @$pb.TagNumber(7)
  set priority($core.double value) => $_setDouble(6, value);
  @$pb.TagNumber(7)
  $core.bool hasPriority() => $_has(6);
  @$pb.TagNumber(7)
  void clearPriority() => $_clearField(7);

  @$pb.TagNumber(8)
  $pb.PbList<Label> get labels => $_getList(7);

  /// effort is the single effort level attached to the item, if any.
  @$pb.TagNumber(9)
  Effort get effort => $_getN(8);
  @$pb.TagNumber(9)
  set effort(Effort value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasEffort() => $_has(8);
  @$pb.TagNumber(9)
  void clearEffort() => $_clearField(9);
  @$pb.TagNumber(9)
  Effort ensureEffort() => $_ensure(8);

  /// blockers are the distinct blocking reasons attached to the item.
  @$pb.TagNumber(10)
  $pb.PbList<Blocker> get blockers => $_getList(9);

  /// linked_items are the items linked to this one. The relationship is
  /// symmetric, so a link from A to B appears on B as well.
  @$pb.TagNumber(11)
  $pb.PbList<Item> get linkedItems => $_getList(10);

  /// comments are the remarks attached to the item, in creation order.
  @$pb.TagNumber(12)
  $pb.PbList<Comment> get comments => $_getList(11);

  /// calendar_event_url links to the Google Calendar event of the item. It is
  /// empty when the item has no event.
  @$pb.TagNumber(13)
  $core.String get calendarEventUrl => $_getSZ(12);
  @$pb.TagNumber(13)
  set calendarEventUrl($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasCalendarEventUrl() => $_has(12);
  @$pb.TagNumber(13)
  void clearCalendarEventUrl() => $_clearField(13);

  /// github_issue_url links to the GitHub issue of the item. It is empty when
  /// the item has no issue.
  @$pb.TagNumber(14)
  $core.String get githubIssueUrl => $_getSZ(13);
  @$pb.TagNumber(14)
  set githubIssueUrl($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasGithubIssueUrl() => $_has(13);
  @$pb.TagNumber(14)
  void clearGithubIssueUrl() => $_clearField(14);
}

class ListItemsRequest extends $pb.GeneratedMessage {
  factory ListItemsRequest({
    $core.Iterable<$core.String>? labels,
    ItemView? view,
    $core.String? search,
  }) {
    final result = ListItemsRequest._();
    if (labels != null) result.labels.addAll(labels);
    if (view != null) result.view = view;
    if (search != null) result.search = search;
    return result;
  }

  ListItemsRequest._();

  factory ListItemsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListItemsRequest()..mergeFromBuffer(data, registry);
  factory ListItemsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListItemsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListItemsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: ListItemsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'labels')
    ..aE<ItemView>(2, _omitFieldNames ? '' : 'view',
        enumValues: ItemView.values)
    ..aOS(3, _omitFieldNames ? '' : 'search')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListItemsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListItemsRequest copyWith(void Function(ListItemsRequest) updates) =>
      super.copyWith((message) => updates(message as ListItemsRequest))
          as ListItemsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListItemsRequest() / ListItemsRequest.new instead')
  static ListItemsRequest create() => ListItemsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListItemsRequest._();
  @$core.override
  ListItemsRequest createEmptyInstance() => ListItemsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListItemsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListItemsRequest>(
          ListItemsRequest.$_createMessage);
  static ListItemsRequest? _defaultInstance;

  /// labels restricts the result to items carrying every one of these labels.
  /// An unknown name therefore yields no results.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get labels => $_getList(0);

  /// view narrows the result to a single bucket. Leaving it unset returns both
  /// the active and completed items as before.
  @$pb.TagNumber(2)
  ItemView get view => $_getN(1);
  @$pb.TagNumber(2)
  set view(ItemView value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasView() => $_has(1);
  @$pb.TagNumber(2)
  void clearView() => $_clearField(2);

  /// search narrows the result to items whose title or description contains
  /// the given substring (case-insensitive). An empty string applies no text
  /// filter.
  @$pb.TagNumber(3)
  $core.String get search => $_getSZ(2);
  @$pb.TagNumber(3)
  set search($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSearch() => $_has(2);
  @$pb.TagNumber(3)
  void clearSearch() => $_clearField(3);
}

class ListItemsResponse extends $pb.GeneratedMessage {
  factory ListItemsResponse({
    $core.Iterable<Item>? active,
    $core.Iterable<Item>? completed,
  }) {
    final result = ListItemsResponse._();
    if (active != null) result.active.addAll(active);
    if (completed != null) result.completed.addAll(completed);
    return result;
  }

  ListItemsResponse._();

  factory ListItemsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListItemsResponse()..mergeFromBuffer(data, registry);
  factory ListItemsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListItemsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListItemsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: ListItemsResponse.$_createMessage)
    ..pPM<Item>(1, _omitFieldNames ? '' : 'active',
        subBuilder: Item.$_createMessage)
    ..pPM<Item>(2, _omitFieldNames ? '' : 'completed',
        subBuilder: Item.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListItemsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListItemsResponse copyWith(void Function(ListItemsResponse) updates) =>
      super.copyWith((message) => updates(message as ListItemsResponse))
          as ListItemsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListItemsResponse() / ListItemsResponse.new instead')
  static ListItemsResponse create() => ListItemsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListItemsResponse._();
  @$core.override
  ListItemsResponse createEmptyInstance() => ListItemsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListItemsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListItemsResponse>(
          ListItemsResponse.$_createMessage);
  static ListItemsResponse? _defaultInstance;

  /// active holds the items that are not yet done, in manual order.
  @$pb.TagNumber(1)
  $pb.PbList<Item> get active => $_getList(0);

  /// completed holds the done items, most recently updated first.
  @$pb.TagNumber(2)
  $pb.PbList<Item> get completed => $_getList(1);
}

class CreateItemRequest extends $pb.GeneratedMessage {
  factory CreateItemRequest({
    $core.String? title,
    $core.String? description,
    $2.Timestamp? dueDate,
    $core.int? listId,
    $core.Iterable<$core.String>? labels,
    $core.String? effort,
    $core.Iterable<$core.int>? linkItemIds,
    $core.String? calendarEventUrl,
    $core.String? githubIssueUrl,
  }) {
    final result = CreateItemRequest._();
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (dueDate != null) result.dueDate = dueDate;
    if (listId != null) result.listId = listId;
    if (labels != null) result.labels.addAll(labels);
    if (effort != null) result.effort = effort;
    if (linkItemIds != null) result.linkItemIds.addAll(linkItemIds);
    if (calendarEventUrl != null) result.calendarEventUrl = calendarEventUrl;
    if (githubIssueUrl != null) result.githubIssueUrl = githubIssueUrl;
    return result;
  }

  CreateItemRequest._();

  factory CreateItemRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateItemRequest()..mergeFromBuffer(data, registry);
  factory CreateItemRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateItemRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateItemRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: CreateItemRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'title')
    ..aOS(2, _omitFieldNames ? '' : 'description')
    ..aOM<$2.Timestamp>(3, _omitFieldNames ? '' : 'dueDate',
        subBuilder: $2.Timestamp.$_createMessage)
    ..aI(4, _omitFieldNames ? '' : 'listId', fieldType: $pb.PbFieldType.OU3)
    ..pPS(5, _omitFieldNames ? '' : 'labels')
    ..aOS(6, _omitFieldNames ? '' : 'effort')
    ..p<$core.int>(7, _omitFieldNames ? '' : 'linkItemIds', $pb.PbFieldType.KU3)
    ..aOS(8, _omitFieldNames ? '' : 'calendarEventUrl')
    ..aOS(9, _omitFieldNames ? '' : 'githubIssueUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateItemRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateItemRequest copyWith(void Function(CreateItemRequest) updates) =>
      super.copyWith((message) => updates(message as CreateItemRequest))
          as CreateItemRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateItemRequest() / CreateItemRequest.new instead')
  static CreateItemRequest create() => CreateItemRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateItemRequest._();
  @$core.override
  CreateItemRequest createEmptyInstance() => CreateItemRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateItemRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateItemRequest>(
          CreateItemRequest.$_createMessage);
  static CreateItemRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get title => $_getSZ(0);
  @$pb.TagNumber(1)
  set title($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTitle() => $_has(0);
  @$pb.TagNumber(1)
  void clearTitle() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get description => $_getSZ(1);
  @$pb.TagNumber(2)
  set description($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDescription() => $_has(1);
  @$pb.TagNumber(2)
  void clearDescription() => $_clearField(2);

  @$pb.TagNumber(3)
  $2.Timestamp get dueDate => $_getN(2);
  @$pb.TagNumber(3)
  set dueDate($2.Timestamp value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasDueDate() => $_has(2);
  @$pb.TagNumber(3)
  void clearDueDate() => $_clearField(3);
  @$pb.TagNumber(3)
  $2.Timestamp ensureDueDate() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.int get listId => $_getIZ(3);
  @$pb.TagNumber(4)
  set listId($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasListId() => $_has(3);
  @$pb.TagNumber(4)
  void clearListId() => $_clearField(4);

  /// labels are created on the fly when they do not exist yet.
  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get labels => $_getList(4);

  /// effort is the name of an existing effort to attach to the item. An empty
  /// string leaves the item without an effort. Unknown names are reported.
  @$pb.TagNumber(6)
  $core.String get effort => $_getSZ(5);
  @$pb.TagNumber(6)
  set effort($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasEffort() => $_has(5);
  @$pb.TagNumber(6)
  void clearEffort() => $_clearField(6);

  /// link_item_ids are the ids of existing items to link to. The relationship
  /// is symmetric. Unknown or cross-user ids are reported; self-links are
  /// rejected.
  @$pb.TagNumber(7)
  $pb.PbList<$core.int> get linkItemIds => $_getList(6);

  /// calendar_event_url links to a Google Calendar event (an https URL on
  /// calendar.google.com, google.com/calendar or calendar.app.google). An
  /// empty string leaves the item without an event.
  @$pb.TagNumber(8)
  $core.String get calendarEventUrl => $_getSZ(7);
  @$pb.TagNumber(8)
  set calendarEventUrl($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCalendarEventUrl() => $_has(7);
  @$pb.TagNumber(8)
  void clearCalendarEventUrl() => $_clearField(8);

  /// github_issue_url links to a GitHub issue
  /// (https://github.com/<owner>/<repo>/issues/<number>). An empty string
  /// leaves the item without an issue.
  @$pb.TagNumber(9)
  $core.String get githubIssueUrl => $_getSZ(8);
  @$pb.TagNumber(9)
  set githubIssueUrl($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasGithubIssueUrl() => $_has(8);
  @$pb.TagNumber(9)
  void clearGithubIssueUrl() => $_clearField(9);
}

/// GetItemRequest identifies a single item by id.
class GetItemRequest extends $pb.GeneratedMessage {
  factory GetItemRequest({
    $core.int? id,
  }) {
    final result = GetItemRequest._();
    if (id != null) result.id = id;
    return result;
  }

  GetItemRequest._();

  factory GetItemRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetItemRequest()..mergeFromBuffer(data, registry);
  factory GetItemRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetItemRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetItemRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: GetItemRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetItemRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetItemRequest copyWith(void Function(GetItemRequest) updates) =>
      super.copyWith((message) => updates(message as GetItemRequest))
          as GetItemRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetItemRequest() / GetItemRequest.new instead')
  static GetItemRequest create() => GetItemRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetItemRequest._();
  @$core.override
  GetItemRequest createEmptyInstance() => GetItemRequest._();
  @$core.pragma('dart2js:noInline')
  static GetItemRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetItemRequest>(
          GetItemRequest.$_createMessage);
  static GetItemRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

/// DeleteItemRequest identifies a single item to delete by id. Only untriaged
/// items (not done, no priority) without linked items may be deleted.
class DeleteItemRequest extends $pb.GeneratedMessage {
  factory DeleteItemRequest({
    $core.int? id,
  }) {
    final result = DeleteItemRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeleteItemRequest._();

  factory DeleteItemRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteItemRequest()..mergeFromBuffer(data, registry);
  factory DeleteItemRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteItemRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteItemRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: DeleteItemRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteItemRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteItemRequest copyWith(void Function(DeleteItemRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteItemRequest))
          as DeleteItemRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeleteItemRequest() / DeleteItemRequest.new instead')
  static DeleteItemRequest create() => DeleteItemRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteItemRequest._();
  @$core.override
  DeleteItemRequest createEmptyInstance() => DeleteItemRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteItemRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeleteItemRequest>(
          DeleteItemRequest.$_createMessage);
  static DeleteItemRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

enum MoveItemRequest_Anchor { beforeId, afterId, top, bottom, notSet }

class MoveItemRequest extends $pb.GeneratedMessage {
  factory MoveItemRequest({
    $core.int? id,
    $core.int? beforeId,
    $core.int? afterId,
    $core.bool? changeList,
    $core.int? listId,
    $core.bool? top,
    $core.bool? bottom,
  }) {
    final result = MoveItemRequest._();
    if (id != null) result.id = id;
    if (beforeId != null) result.beforeId = beforeId;
    if (afterId != null) result.afterId = afterId;
    if (changeList != null) result.changeList = changeList;
    if (listId != null) result.listId = listId;
    if (top != null) result.top = top;
    if (bottom != null) result.bottom = bottom;
    return result;
  }

  MoveItemRequest._();

  factory MoveItemRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MoveItemRequest()..mergeFromBuffer(data, registry);
  factory MoveItemRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MoveItemRequest()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, MoveItemRequest_Anchor>
      _MoveItemRequest_AnchorByTag = {
    2: MoveItemRequest_Anchor.beforeId,
    3: MoveItemRequest_Anchor.afterId,
    6: MoveItemRequest_Anchor.top,
    7: MoveItemRequest_Anchor.bottom,
    0: MoveItemRequest_Anchor.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MoveItemRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: MoveItemRequest.$_createMessage)
    ..oo(0, [2, 3, 6, 7])
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'beforeId', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'afterId', fieldType: $pb.PbFieldType.OU3)
    ..aOB(4, _omitFieldNames ? '' : 'changeList')
    ..aI(5, _omitFieldNames ? '' : 'listId', fieldType: $pb.PbFieldType.OU3)
    ..aOB(6, _omitFieldNames ? '' : 'top')
    ..aOB(7, _omitFieldNames ? '' : 'bottom')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MoveItemRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MoveItemRequest copyWith(void Function(MoveItemRequest) updates) =>
      super.copyWith((message) => updates(message as MoveItemRequest))
          as MoveItemRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MoveItemRequest() / MoveItemRequest.new instead')
  static MoveItemRequest create() => MoveItemRequest._();
  static $pb.GeneratedMessage $_createMessage() => MoveItemRequest._();
  @$core.override
  MoveItemRequest createEmptyInstance() => MoveItemRequest._();
  @$core.pragma('dart2js:noInline')
  static MoveItemRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MoveItemRequest>(
          MoveItemRequest.$_createMessage);
  static MoveItemRequest? _defaultInstance;

  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  MoveItemRequest_Anchor whichAnchor() =>
      _MoveItemRequest_AnchorByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  void clearAnchor() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// before_id places the item immediately before the identified item. The
  /// anchor must already carry a priority (i.e. be triaged).
  @$pb.TagNumber(2)
  $core.int get beforeId => $_getIZ(1);
  @$pb.TagNumber(2)
  set beforeId($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBeforeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearBeforeId() => $_clearField(2);

  /// after_id places the item immediately after the identified item. The
  /// anchor must already carry a priority (i.e. be triaged).
  @$pb.TagNumber(3)
  $core.int get afterId => $_getIZ(2);
  @$pb.TagNumber(3)
  set afterId($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAfterId() => $_has(2);
  @$pb.TagNumber(3)
  void clearAfterId() => $_clearField(3);

  /// change_list reports whether list_id should be applied. It distinguishes
  /// leaving the list untouched from clearing it.
  @$pb.TagNumber(4)
  $core.bool get changeList => $_getBF(3);
  @$pb.TagNumber(4)
  set changeList($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasChangeList() => $_has(3);
  @$pb.TagNumber(4)
  void clearChangeList() => $_clearField(4);

  /// list_id is applied only when change_list is true. Leaving it unset while
  /// change_list is true detaches the item from its list.
  @$pb.TagNumber(5)
  $core.int get listId => $_getIZ(4);
  @$pb.TagNumber(5)
  set listId($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasListId() => $_has(4);
  @$pb.TagNumber(5)
  void clearListId() => $_clearField(5);

  /// top assigns the highest priority, used to triage an item when no
  /// prioritised anchor exists yet.
  @$pb.TagNumber(6)
  $core.bool get top => $_getBF(5);
  @$pb.TagNumber(6)
  set top($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTop() => $_has(5);
  @$pb.TagNumber(6)
  void clearTop() => $_clearField(6);

  /// bottom assigns the lowest priority, used to triage an item when no
  /// prioritised anchor exists yet.
  @$pb.TagNumber(7)
  $core.bool get bottom => $_getBF(6);
  @$pb.TagNumber(7)
  set bottom($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasBottom() => $_has(6);
  @$pb.TagNumber(7)
  void clearBottom() => $_clearField(7);
}

class SetItemDoneRequest extends $pb.GeneratedMessage {
  factory SetItemDoneRequest({
    $core.int? id,
    $core.bool? done,
  }) {
    final result = SetItemDoneRequest._();
    if (id != null) result.id = id;
    if (done != null) result.done = done;
    return result;
  }

  SetItemDoneRequest._();

  factory SetItemDoneRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetItemDoneRequest()..mergeFromBuffer(data, registry);
  factory SetItemDoneRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetItemDoneRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetItemDoneRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: SetItemDoneRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOB(2, _omitFieldNames ? '' : 'done')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetItemDoneRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetItemDoneRequest copyWith(void Function(SetItemDoneRequest) updates) =>
      super.copyWith((message) => updates(message as SetItemDoneRequest))
          as SetItemDoneRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetItemDoneRequest() / SetItemDoneRequest.new instead')
  static SetItemDoneRequest create() => SetItemDoneRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetItemDoneRequest._();
  @$core.override
  SetItemDoneRequest createEmptyInstance() => SetItemDoneRequest._();
  @$core.pragma('dart2js:noInline')
  static SetItemDoneRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetItemDoneRequest>(
          SetItemDoneRequest.$_createMessage);
  static SetItemDoneRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get done => $_getBF(1);
  @$pb.TagNumber(2)
  set done($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDone() => $_has(1);
  @$pb.TagNumber(2)
  void clearDone() => $_clearField(2);
}

class UpdateItemLabelsRequest extends $pb.GeneratedMessage {
  factory UpdateItemLabelsRequest({
    $core.int? id,
    $core.Iterable<$core.String>? add,
    $core.Iterable<$core.String>? remove,
  }) {
    final result = UpdateItemLabelsRequest._();
    if (id != null) result.id = id;
    if (add != null) result.add.addAll(add);
    if (remove != null) result.remove.addAll(remove);
    return result;
  }

  UpdateItemLabelsRequest._();

  factory UpdateItemLabelsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateItemLabelsRequest()..mergeFromBuffer(data, registry);
  factory UpdateItemLabelsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateItemLabelsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateItemLabelsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: UpdateItemLabelsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..pPS(2, _omitFieldNames ? '' : 'add')
    ..pPS(3, _omitFieldNames ? '' : 'remove')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateItemLabelsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateItemLabelsRequest copyWith(
          void Function(UpdateItemLabelsRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateItemLabelsRequest))
          as UpdateItemLabelsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateItemLabelsRequest() / UpdateItemLabelsRequest.new instead')
  static UpdateItemLabelsRequest create() => UpdateItemLabelsRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateItemLabelsRequest._();
  @$core.override
  UpdateItemLabelsRequest createEmptyInstance() => UpdateItemLabelsRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateItemLabelsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateItemLabelsRequest>(
          UpdateItemLabelsRequest.$_createMessage);
  static UpdateItemLabelsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// add names labels to attach, creating any that do not exist yet.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get add => $_getList(1);

  /// remove names labels to detach. Names that are not known labels are
  /// ignored rather than being created only to be detached again.
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get remove => $_getList(2);
}

class UpdateItemLinksRequest extends $pb.GeneratedMessage {
  factory UpdateItemLinksRequest({
    $core.int? id,
    $core.Iterable<$core.int>? add,
    $core.Iterable<$core.int>? remove,
  }) {
    final result = UpdateItemLinksRequest._();
    if (id != null) result.id = id;
    if (add != null) result.add.addAll(add);
    if (remove != null) result.remove.addAll(remove);
    return result;
  }

  UpdateItemLinksRequest._();

  factory UpdateItemLinksRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateItemLinksRequest()..mergeFromBuffer(data, registry);
  factory UpdateItemLinksRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateItemLinksRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateItemLinksRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: UpdateItemLinksRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..p<$core.int>(2, _omitFieldNames ? '' : 'add', $pb.PbFieldType.KU3)
    ..p<$core.int>(3, _omitFieldNames ? '' : 'remove', $pb.PbFieldType.KU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateItemLinksRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateItemLinksRequest copyWith(
          void Function(UpdateItemLinksRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateItemLinksRequest))
          as UpdateItemLinksRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateItemLinksRequest() / UpdateItemLinksRequest.new instead')
  static UpdateItemLinksRequest create() => UpdateItemLinksRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateItemLinksRequest._();
  @$core.override
  UpdateItemLinksRequest createEmptyInstance() => UpdateItemLinksRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateItemLinksRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateItemLinksRequest>(
          UpdateItemLinksRequest.$_createMessage);
  static UpdateItemLinksRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// add are the ids of items to link to. The relationship is symmetric, so
  /// each link also attaches to the target item. Self-links are rejected.
  @$pb.TagNumber(2)
  $pb.PbList<$core.int> get add => $_getList(1);

  /// remove are the ids of items to unlink. Removing a link detaches it on
  /// both sides.
  @$pb.TagNumber(3)
  $pb.PbList<$core.int> get remove => $_getList(2);
}

class UpdateItemDueDateRequest extends $pb.GeneratedMessage {
  factory UpdateItemDueDateRequest({
    $core.int? id,
    $2.Timestamp? dueDate,
  }) {
    final result = UpdateItemDueDateRequest._();
    if (id != null) result.id = id;
    if (dueDate != null) result.dueDate = dueDate;
    return result;
  }

  UpdateItemDueDateRequest._();

  factory UpdateItemDueDateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateItemDueDateRequest()..mergeFromBuffer(data, registry);
  factory UpdateItemDueDateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateItemDueDateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateItemDueDateRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: UpdateItemDueDateRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOM<$2.Timestamp>(2, _omitFieldNames ? '' : 'dueDate',
        subBuilder: $2.Timestamp.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateItemDueDateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateItemDueDateRequest copyWith(
          void Function(UpdateItemDueDateRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateItemDueDateRequest))
          as UpdateItemDueDateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateItemDueDateRequest() / UpdateItemDueDateRequest.new instead')
  static UpdateItemDueDateRequest create() => UpdateItemDueDateRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateItemDueDateRequest._();
  @$core.override
  UpdateItemDueDateRequest createEmptyInstance() =>
      UpdateItemDueDateRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateItemDueDateRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateItemDueDateRequest>(
          UpdateItemDueDateRequest.$_createMessage);
  static UpdateItemDueDateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// due_date sets the date when present; leaving it unset clears the date.
  @$pb.TagNumber(2)
  $2.Timestamp get dueDate => $_getN(1);
  @$pb.TagNumber(2)
  set dueDate($2.Timestamp value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasDueDate() => $_has(1);
  @$pb.TagNumber(2)
  void clearDueDate() => $_clearField(2);
  @$pb.TagNumber(2)
  $2.Timestamp ensureDueDate() => $_ensure(1);
}

class UpdateItemCalendarEventRequest extends $pb.GeneratedMessage {
  factory UpdateItemCalendarEventRequest({
    $core.int? id,
    $core.String? calendarEventUrl,
  }) {
    final result = UpdateItemCalendarEventRequest._();
    if (id != null) result.id = id;
    if (calendarEventUrl != null) result.calendarEventUrl = calendarEventUrl;
    return result;
  }

  UpdateItemCalendarEventRequest._();

  factory UpdateItemCalendarEventRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateItemCalendarEventRequest()..mergeFromBuffer(data, registry);
  factory UpdateItemCalendarEventRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateItemCalendarEventRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateItemCalendarEventRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: UpdateItemCalendarEventRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'calendarEventUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateItemCalendarEventRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateItemCalendarEventRequest copyWith(
          void Function(UpdateItemCalendarEventRequest) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateItemCalendarEventRequest))
          as UpdateItemCalendarEventRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateItemCalendarEventRequest() / UpdateItemCalendarEventRequest.new instead')
  static UpdateItemCalendarEventRequest create() =>
      UpdateItemCalendarEventRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateItemCalendarEventRequest._();
  @$core.override
  UpdateItemCalendarEventRequest createEmptyInstance() =>
      UpdateItemCalendarEventRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateItemCalendarEventRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateItemCalendarEventRequest>(
          UpdateItemCalendarEventRequest.$_createMessage);
  static UpdateItemCalendarEventRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// calendar_event_url sets the link to a Google Calendar event; an empty
  /// string clears it.
  @$pb.TagNumber(2)
  $core.String get calendarEventUrl => $_getSZ(1);
  @$pb.TagNumber(2)
  set calendarEventUrl($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCalendarEventUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearCalendarEventUrl() => $_clearField(2);
}

class UpdateItemGithubIssueRequest extends $pb.GeneratedMessage {
  factory UpdateItemGithubIssueRequest({
    $core.int? id,
    $core.String? githubIssueUrl,
  }) {
    final result = UpdateItemGithubIssueRequest._();
    if (id != null) result.id = id;
    if (githubIssueUrl != null) result.githubIssueUrl = githubIssueUrl;
    return result;
  }

  UpdateItemGithubIssueRequest._();

  factory UpdateItemGithubIssueRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateItemGithubIssueRequest()..mergeFromBuffer(data, registry);
  factory UpdateItemGithubIssueRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateItemGithubIssueRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateItemGithubIssueRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: UpdateItemGithubIssueRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'githubIssueUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateItemGithubIssueRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateItemGithubIssueRequest copyWith(
          void Function(UpdateItemGithubIssueRequest) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateItemGithubIssueRequest))
          as UpdateItemGithubIssueRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateItemGithubIssueRequest() / UpdateItemGithubIssueRequest.new instead')
  static UpdateItemGithubIssueRequest create() =>
      UpdateItemGithubIssueRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateItemGithubIssueRequest._();
  @$core.override
  UpdateItemGithubIssueRequest createEmptyInstance() =>
      UpdateItemGithubIssueRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateItemGithubIssueRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateItemGithubIssueRequest>(
          UpdateItemGithubIssueRequest.$_createMessage);
  static UpdateItemGithubIssueRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// github_issue_url sets the link to a GitHub issue
  /// (https://github.com/<owner>/<repo>/issues/<number>); an empty string
  /// clears it.
  @$pb.TagNumber(2)
  $core.String get githubIssueUrl => $_getSZ(1);
  @$pb.TagNumber(2)
  set githubIssueUrl($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasGithubIssueUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearGithubIssueUrl() => $_clearField(2);
}

/// UpdateItemRequest changes the editable text fields of an item. The title
/// must be non-empty; an empty description clears the field.
class UpdateItemRequest extends $pb.GeneratedMessage {
  factory UpdateItemRequest({
    $core.int? id,
    $core.String? title,
    $core.String? description,
  }) {
    final result = UpdateItemRequest._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    return result;
  }

  UpdateItemRequest._();

  factory UpdateItemRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateItemRequest()..mergeFromBuffer(data, registry);
  factory UpdateItemRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateItemRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateItemRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: UpdateItemRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateItemRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateItemRequest copyWith(void Function(UpdateItemRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateItemRequest))
          as UpdateItemRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateItemRequest() / UpdateItemRequest.new instead')
  static UpdateItemRequest create() => UpdateItemRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateItemRequest._();
  @$core.override
  UpdateItemRequest createEmptyInstance() => UpdateItemRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateItemRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UpdateItemRequest>(
          UpdateItemRequest.$_createMessage);
  static UpdateItemRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);
}

class ListLabelsRequest extends $pb.GeneratedMessage {
  factory ListLabelsRequest() => ListLabelsRequest._();

  ListLabelsRequest._();

  factory ListLabelsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListLabelsRequest()..mergeFromBuffer(data, registry);
  factory ListLabelsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListLabelsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListLabelsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: ListLabelsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListLabelsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListLabelsRequest copyWith(void Function(ListLabelsRequest) updates) =>
      super.copyWith((message) => updates(message as ListLabelsRequest))
          as ListLabelsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListLabelsRequest() / ListLabelsRequest.new instead')
  static ListLabelsRequest create() => ListLabelsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListLabelsRequest._();
  @$core.override
  ListLabelsRequest createEmptyInstance() => ListLabelsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListLabelsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListLabelsRequest>(
          ListLabelsRequest.$_createMessage);
  static ListLabelsRequest? _defaultInstance;
}

class ListLabelsResponse extends $pb.GeneratedMessage {
  factory ListLabelsResponse({
    $core.Iterable<Label>? labels,
  }) {
    final result = ListLabelsResponse._();
    if (labels != null) result.labels.addAll(labels);
    return result;
  }

  ListLabelsResponse._();

  factory ListLabelsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListLabelsResponse()..mergeFromBuffer(data, registry);
  factory ListLabelsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListLabelsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListLabelsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: ListLabelsResponse.$_createMessage)
    ..pPM<Label>(1, _omitFieldNames ? '' : 'labels',
        subBuilder: Label.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListLabelsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListLabelsResponse copyWith(void Function(ListLabelsResponse) updates) =>
      super.copyWith((message) => updates(message as ListLabelsResponse))
          as ListLabelsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListLabelsResponse() / ListLabelsResponse.new instead')
  static ListLabelsResponse create() => ListLabelsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListLabelsResponse._();
  @$core.override
  ListLabelsResponse createEmptyInstance() => ListLabelsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListLabelsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListLabelsResponse>(
          ListLabelsResponse.$_createMessage);
  static ListLabelsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Label> get labels => $_getList(0);
}

class CreateLabelRequest extends $pb.GeneratedMessage {
  factory CreateLabelRequest({
    $core.String? name,
    $core.String? colour,
  }) {
    final result = CreateLabelRequest._();
    if (name != null) result.name = name;
    if (colour != null) result.colour = colour;
    return result;
  }

  CreateLabelRequest._();

  factory CreateLabelRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateLabelRequest()..mergeFromBuffer(data, registry);
  factory CreateLabelRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateLabelRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateLabelRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: CreateLabelRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'colour')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateLabelRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateLabelRequest copyWith(void Function(CreateLabelRequest) updates) =>
      super.copyWith((message) => updates(message as CreateLabelRequest))
          as CreateLabelRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateLabelRequest() / CreateLabelRequest.new instead')
  static CreateLabelRequest create() => CreateLabelRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateLabelRequest._();
  @$core.override
  CreateLabelRequest createEmptyInstance() => CreateLabelRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateLabelRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateLabelRequest>(
          CreateLabelRequest.$_createMessage);
  static CreateLabelRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get colour => $_getSZ(1);
  @$pb.TagNumber(2)
  set colour($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasColour() => $_has(1);
  @$pb.TagNumber(2)
  void clearColour() => $_clearField(2);
}

class RenameLabelRequest extends $pb.GeneratedMessage {
  factory RenameLabelRequest({
    $core.int? id,
    $core.String? name,
    $core.String? colour,
  }) {
    final result = RenameLabelRequest._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (colour != null) result.colour = colour;
    return result;
  }

  RenameLabelRequest._();

  factory RenameLabelRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameLabelRequest()..mergeFromBuffer(data, registry);
  factory RenameLabelRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameLabelRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RenameLabelRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: RenameLabelRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'colour')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameLabelRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameLabelRequest copyWith(void Function(RenameLabelRequest) updates) =>
      super.copyWith((message) => updates(message as RenameLabelRequest))
          as RenameLabelRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RenameLabelRequest() / RenameLabelRequest.new instead')
  static RenameLabelRequest create() => RenameLabelRequest._();
  static $pb.GeneratedMessage $_createMessage() => RenameLabelRequest._();
  @$core.override
  RenameLabelRequest createEmptyInstance() => RenameLabelRequest._();
  @$core.pragma('dart2js:noInline')
  static RenameLabelRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RenameLabelRequest>(
          RenameLabelRequest.$_createMessage);
  static RenameLabelRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get colour => $_getSZ(2);
  @$pb.TagNumber(3)
  set colour($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasColour() => $_has(2);
  @$pb.TagNumber(3)
  void clearColour() => $_clearField(3);
}

class DeleteLabelRequest extends $pb.GeneratedMessage {
  factory DeleteLabelRequest({
    $core.int? id,
  }) {
    final result = DeleteLabelRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeleteLabelRequest._();

  factory DeleteLabelRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteLabelRequest()..mergeFromBuffer(data, registry);
  factory DeleteLabelRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteLabelRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteLabelRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: DeleteLabelRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteLabelRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteLabelRequest copyWith(void Function(DeleteLabelRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteLabelRequest))
          as DeleteLabelRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeleteLabelRequest() / DeleteLabelRequest.new instead')
  static DeleteLabelRequest create() => DeleteLabelRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteLabelRequest._();
  @$core.override
  DeleteLabelRequest createEmptyInstance() => DeleteLabelRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteLabelRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteLabelRequest>(
          DeleteLabelRequest.$_createMessage);
  static DeleteLabelRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class SetItemEffortRequest extends $pb.GeneratedMessage {
  factory SetItemEffortRequest({
    $core.int? id,
    $core.String? effort,
  }) {
    final result = SetItemEffortRequest._();
    if (id != null) result.id = id;
    if (effort != null) result.effort = effort;
    return result;
  }

  SetItemEffortRequest._();

  factory SetItemEffortRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetItemEffortRequest()..mergeFromBuffer(data, registry);
  factory SetItemEffortRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetItemEffortRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetItemEffortRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: SetItemEffortRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'effort')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetItemEffortRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetItemEffortRequest copyWith(void Function(SetItemEffortRequest) updates) =>
      super.copyWith((message) => updates(message as SetItemEffortRequest))
          as SetItemEffortRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetItemEffortRequest() / SetItemEffortRequest.new instead')
  static SetItemEffortRequest create() => SetItemEffortRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetItemEffortRequest._();
  @$core.override
  SetItemEffortRequest createEmptyInstance() => SetItemEffortRequest._();
  @$core.pragma('dart2js:noInline')
  static SetItemEffortRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetItemEffortRequest>(
          SetItemEffortRequest.$_createMessage);
  static SetItemEffortRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// effort names an existing effort to attach. An empty string clears the
  /// item's effort. Unknown names are reported rather than being created.
  @$pb.TagNumber(2)
  $core.String get effort => $_getSZ(1);
  @$pb.TagNumber(2)
  set effort($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEffort() => $_has(1);
  @$pb.TagNumber(2)
  void clearEffort() => $_clearField(2);
}

class ListEffortsRequest extends $pb.GeneratedMessage {
  factory ListEffortsRequest() => ListEffortsRequest._();

  ListEffortsRequest._();

  factory ListEffortsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListEffortsRequest()..mergeFromBuffer(data, registry);
  factory ListEffortsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListEffortsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListEffortsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: ListEffortsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListEffortsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListEffortsRequest copyWith(void Function(ListEffortsRequest) updates) =>
      super.copyWith((message) => updates(message as ListEffortsRequest))
          as ListEffortsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListEffortsRequest() / ListEffortsRequest.new instead')
  static ListEffortsRequest create() => ListEffortsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListEffortsRequest._();
  @$core.override
  ListEffortsRequest createEmptyInstance() => ListEffortsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListEffortsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListEffortsRequest>(
          ListEffortsRequest.$_createMessage);
  static ListEffortsRequest? _defaultInstance;
}

class ListEffortsResponse extends $pb.GeneratedMessage {
  factory ListEffortsResponse({
    $core.Iterable<Effort>? efforts,
  }) {
    final result = ListEffortsResponse._();
    if (efforts != null) result.efforts.addAll(efforts);
    return result;
  }

  ListEffortsResponse._();

  factory ListEffortsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListEffortsResponse()..mergeFromBuffer(data, registry);
  factory ListEffortsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListEffortsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListEffortsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: ListEffortsResponse.$_createMessage)
    ..pPM<Effort>(1, _omitFieldNames ? '' : 'efforts',
        subBuilder: Effort.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListEffortsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListEffortsResponse copyWith(void Function(ListEffortsResponse) updates) =>
      super.copyWith((message) => updates(message as ListEffortsResponse))
          as ListEffortsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListEffortsResponse() / ListEffortsResponse.new instead')
  static ListEffortsResponse create() => ListEffortsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListEffortsResponse._();
  @$core.override
  ListEffortsResponse createEmptyInstance() => ListEffortsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListEffortsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListEffortsResponse>(
          ListEffortsResponse.$_createMessage);
  static ListEffortsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Effort> get efforts => $_getList(0);
}

class CreateEffortRequest extends $pb.GeneratedMessage {
  factory CreateEffortRequest({
    $core.String? name,
  }) {
    final result = CreateEffortRequest._();
    if (name != null) result.name = name;
    return result;
  }

  CreateEffortRequest._();

  factory CreateEffortRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateEffortRequest()..mergeFromBuffer(data, registry);
  factory CreateEffortRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateEffortRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateEffortRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: CreateEffortRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateEffortRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateEffortRequest copyWith(void Function(CreateEffortRequest) updates) =>
      super.copyWith((message) => updates(message as CreateEffortRequest))
          as CreateEffortRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CreateEffortRequest() / CreateEffortRequest.new instead')
  static CreateEffortRequest create() => CreateEffortRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateEffortRequest._();
  @$core.override
  CreateEffortRequest createEmptyInstance() => CreateEffortRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateEffortRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateEffortRequest>(
          CreateEffortRequest.$_createMessage);
  static CreateEffortRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);
}

class RenameEffortRequest extends $pb.GeneratedMessage {
  factory RenameEffortRequest({
    $core.int? id,
    $core.String? name,
  }) {
    final result = RenameEffortRequest._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    return result;
  }

  RenameEffortRequest._();

  factory RenameEffortRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameEffortRequest()..mergeFromBuffer(data, registry);
  factory RenameEffortRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameEffortRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RenameEffortRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: RenameEffortRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameEffortRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameEffortRequest copyWith(void Function(RenameEffortRequest) updates) =>
      super.copyWith((message) => updates(message as RenameEffortRequest))
          as RenameEffortRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use RenameEffortRequest() / RenameEffortRequest.new instead')
  static RenameEffortRequest create() => RenameEffortRequest._();
  static $pb.GeneratedMessage $_createMessage() => RenameEffortRequest._();
  @$core.override
  RenameEffortRequest createEmptyInstance() => RenameEffortRequest._();
  @$core.pragma('dart2js:noInline')
  static RenameEffortRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RenameEffortRequest>(
          RenameEffortRequest.$_createMessage);
  static RenameEffortRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);
}

class DeleteEffortRequest extends $pb.GeneratedMessage {
  factory DeleteEffortRequest({
    $core.int? id,
  }) {
    final result = DeleteEffortRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeleteEffortRequest._();

  factory DeleteEffortRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteEffortRequest()..mergeFromBuffer(data, registry);
  factory DeleteEffortRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteEffortRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteEffortRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: DeleteEffortRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteEffortRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteEffortRequest copyWith(void Function(DeleteEffortRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteEffortRequest))
          as DeleteEffortRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use DeleteEffortRequest() / DeleteEffortRequest.new instead')
  static DeleteEffortRequest create() => DeleteEffortRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteEffortRequest._();
  @$core.override
  DeleteEffortRequest createEmptyInstance() => DeleteEffortRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteEffortRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteEffortRequest>(
          DeleteEffortRequest.$_createMessage);
  static DeleteEffortRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class ListBlockersRequest extends $pb.GeneratedMessage {
  factory ListBlockersRequest({
    $core.int? itemId,
  }) {
    final result = ListBlockersRequest._();
    if (itemId != null) result.itemId = itemId;
    return result;
  }

  ListBlockersRequest._();

  factory ListBlockersRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBlockersRequest()..mergeFromBuffer(data, registry);
  factory ListBlockersRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBlockersRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListBlockersRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: ListBlockersRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'itemId', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBlockersRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBlockersRequest copyWith(void Function(ListBlockersRequest) updates) =>
      super.copyWith((message) => updates(message as ListBlockersRequest))
          as ListBlockersRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListBlockersRequest() / ListBlockersRequest.new instead')
  static ListBlockersRequest create() => ListBlockersRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListBlockersRequest._();
  @$core.override
  ListBlockersRequest createEmptyInstance() => ListBlockersRequest._();
  @$core.pragma('dart2js:noInline')
  static ListBlockersRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListBlockersRequest>(
          ListBlockersRequest.$_createMessage);
  static ListBlockersRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get itemId => $_getIZ(0);
  @$pb.TagNumber(1)
  set itemId($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasItemId() => $_has(0);
  @$pb.TagNumber(1)
  void clearItemId() => $_clearField(1);
}

class ListBlockersResponse extends $pb.GeneratedMessage {
  factory ListBlockersResponse({
    $core.Iterable<Blocker>? blockers,
  }) {
    final result = ListBlockersResponse._();
    if (blockers != null) result.blockers.addAll(blockers);
    return result;
  }

  ListBlockersResponse._();

  factory ListBlockersResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBlockersResponse()..mergeFromBuffer(data, registry);
  factory ListBlockersResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBlockersResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListBlockersResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: ListBlockersResponse.$_createMessage)
    ..pPM<Blocker>(1, _omitFieldNames ? '' : 'blockers',
        subBuilder: Blocker.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBlockersResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBlockersResponse copyWith(void Function(ListBlockersResponse) updates) =>
      super.copyWith((message) => updates(message as ListBlockersResponse))
          as ListBlockersResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListBlockersResponse() / ListBlockersResponse.new instead')
  static ListBlockersResponse create() => ListBlockersResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListBlockersResponse._();
  @$core.override
  ListBlockersResponse createEmptyInstance() => ListBlockersResponse._();
  @$core.pragma('dart2js:noInline')
  static ListBlockersResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListBlockersResponse>(
          ListBlockersResponse.$_createMessage);
  static ListBlockersResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Blocker> get blockers => $_getList(0);
}

class CreateBlockerRequest extends $pb.GeneratedMessage {
  factory CreateBlockerRequest({
    $core.int? itemId,
    $core.String? description,
  }) {
    final result = CreateBlockerRequest._();
    if (itemId != null) result.itemId = itemId;
    if (description != null) result.description = description;
    return result;
  }

  CreateBlockerRequest._();

  factory CreateBlockerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateBlockerRequest()..mergeFromBuffer(data, registry);
  factory CreateBlockerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateBlockerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateBlockerRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: CreateBlockerRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'itemId', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'description')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBlockerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBlockerRequest copyWith(void Function(CreateBlockerRequest) updates) =>
      super.copyWith((message) => updates(message as CreateBlockerRequest))
          as CreateBlockerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateBlockerRequest() / CreateBlockerRequest.new instead')
  static CreateBlockerRequest create() => CreateBlockerRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateBlockerRequest._();
  @$core.override
  CreateBlockerRequest createEmptyInstance() => CreateBlockerRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateBlockerRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateBlockerRequest>(
          CreateBlockerRequest.$_createMessage);
  static CreateBlockerRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get itemId => $_getIZ(0);
  @$pb.TagNumber(1)
  set itemId($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasItemId() => $_has(0);
  @$pb.TagNumber(1)
  void clearItemId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get description => $_getSZ(1);
  @$pb.TagNumber(2)
  set description($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDescription() => $_has(1);
  @$pb.TagNumber(2)
  void clearDescription() => $_clearField(2);
}

class UpdateBlockerRequest extends $pb.GeneratedMessage {
  factory UpdateBlockerRequest({
    $core.int? id,
    $core.String? description,
  }) {
    final result = UpdateBlockerRequest._();
    if (id != null) result.id = id;
    if (description != null) result.description = description;
    return result;
  }

  UpdateBlockerRequest._();

  factory UpdateBlockerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateBlockerRequest()..mergeFromBuffer(data, registry);
  factory UpdateBlockerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateBlockerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateBlockerRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: UpdateBlockerRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'description')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateBlockerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateBlockerRequest copyWith(void Function(UpdateBlockerRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateBlockerRequest))
          as UpdateBlockerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateBlockerRequest() / UpdateBlockerRequest.new instead')
  static UpdateBlockerRequest create() => UpdateBlockerRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateBlockerRequest._();
  @$core.override
  UpdateBlockerRequest createEmptyInstance() => UpdateBlockerRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateBlockerRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateBlockerRequest>(
          UpdateBlockerRequest.$_createMessage);
  static UpdateBlockerRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get description => $_getSZ(1);
  @$pb.TagNumber(2)
  set description($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDescription() => $_has(1);
  @$pb.TagNumber(2)
  void clearDescription() => $_clearField(2);
}

class DeleteBlockerRequest extends $pb.GeneratedMessage {
  factory DeleteBlockerRequest({
    $core.int? id,
  }) {
    final result = DeleteBlockerRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeleteBlockerRequest._();

  factory DeleteBlockerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteBlockerRequest()..mergeFromBuffer(data, registry);
  factory DeleteBlockerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteBlockerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteBlockerRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: DeleteBlockerRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteBlockerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteBlockerRequest copyWith(void Function(DeleteBlockerRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteBlockerRequest))
          as DeleteBlockerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteBlockerRequest() / DeleteBlockerRequest.new instead')
  static DeleteBlockerRequest create() => DeleteBlockerRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteBlockerRequest._();
  @$core.override
  DeleteBlockerRequest createEmptyInstance() => DeleteBlockerRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteBlockerRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteBlockerRequest>(
          DeleteBlockerRequest.$_createMessage);
  static DeleteBlockerRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class ListCommentsRequest extends $pb.GeneratedMessage {
  factory ListCommentsRequest({
    $core.int? itemId,
  }) {
    final result = ListCommentsRequest._();
    if (itemId != null) result.itemId = itemId;
    return result;
  }

  ListCommentsRequest._();

  factory ListCommentsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCommentsRequest()..mergeFromBuffer(data, registry);
  factory ListCommentsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCommentsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListCommentsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: ListCommentsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'itemId', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCommentsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCommentsRequest copyWith(void Function(ListCommentsRequest) updates) =>
      super.copyWith((message) => updates(message as ListCommentsRequest))
          as ListCommentsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListCommentsRequest() / ListCommentsRequest.new instead')
  static ListCommentsRequest create() => ListCommentsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListCommentsRequest._();
  @$core.override
  ListCommentsRequest createEmptyInstance() => ListCommentsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListCommentsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListCommentsRequest>(
          ListCommentsRequest.$_createMessage);
  static ListCommentsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get itemId => $_getIZ(0);
  @$pb.TagNumber(1)
  set itemId($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasItemId() => $_has(0);
  @$pb.TagNumber(1)
  void clearItemId() => $_clearField(1);
}

class ListCommentsResponse extends $pb.GeneratedMessage {
  factory ListCommentsResponse({
    $core.Iterable<Comment>? comments,
  }) {
    final result = ListCommentsResponse._();
    if (comments != null) result.comments.addAll(comments);
    return result;
  }

  ListCommentsResponse._();

  factory ListCommentsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCommentsResponse()..mergeFromBuffer(data, registry);
  factory ListCommentsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCommentsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListCommentsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: ListCommentsResponse.$_createMessage)
    ..pPM<Comment>(1, _omitFieldNames ? '' : 'comments',
        subBuilder: Comment.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCommentsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCommentsResponse copyWith(void Function(ListCommentsResponse) updates) =>
      super.copyWith((message) => updates(message as ListCommentsResponse))
          as ListCommentsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListCommentsResponse() / ListCommentsResponse.new instead')
  static ListCommentsResponse create() => ListCommentsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListCommentsResponse._();
  @$core.override
  ListCommentsResponse createEmptyInstance() => ListCommentsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListCommentsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListCommentsResponse>(
          ListCommentsResponse.$_createMessage);
  static ListCommentsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Comment> get comments => $_getList(0);
}

class CreateCommentRequest extends $pb.GeneratedMessage {
  factory CreateCommentRequest({
    $core.int? itemId,
    $core.String? body,
  }) {
    final result = CreateCommentRequest._();
    if (itemId != null) result.itemId = itemId;
    if (body != null) result.body = body;
    return result;
  }

  CreateCommentRequest._();

  factory CreateCommentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCommentRequest()..mergeFromBuffer(data, registry);
  factory CreateCommentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCommentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateCommentRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: CreateCommentRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'itemId', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCommentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCommentRequest copyWith(void Function(CreateCommentRequest) updates) =>
      super.copyWith((message) => updates(message as CreateCommentRequest))
          as CreateCommentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateCommentRequest() / CreateCommentRequest.new instead')
  static CreateCommentRequest create() => CreateCommentRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateCommentRequest._();
  @$core.override
  CreateCommentRequest createEmptyInstance() => CreateCommentRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateCommentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateCommentRequest>(
          CreateCommentRequest.$_createMessage);
  static CreateCommentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get itemId => $_getIZ(0);
  @$pb.TagNumber(1)
  set itemId($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasItemId() => $_has(0);
  @$pb.TagNumber(1)
  void clearItemId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);
}

class UpdateCommentRequest extends $pb.GeneratedMessage {
  factory UpdateCommentRequest({
    $core.int? id,
    $core.String? body,
  }) {
    final result = UpdateCommentRequest._();
    if (id != null) result.id = id;
    if (body != null) result.body = body;
    return result;
  }

  UpdateCommentRequest._();

  factory UpdateCommentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateCommentRequest()..mergeFromBuffer(data, registry);
  factory UpdateCommentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateCommentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateCommentRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: UpdateCommentRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateCommentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateCommentRequest copyWith(void Function(UpdateCommentRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateCommentRequest))
          as UpdateCommentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateCommentRequest() / UpdateCommentRequest.new instead')
  static UpdateCommentRequest create() => UpdateCommentRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateCommentRequest._();
  @$core.override
  UpdateCommentRequest createEmptyInstance() => UpdateCommentRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateCommentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateCommentRequest>(
          UpdateCommentRequest.$_createMessage);
  static UpdateCommentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);
}

class DeleteCommentRequest extends $pb.GeneratedMessage {
  factory DeleteCommentRequest({
    $core.int? id,
  }) {
    final result = DeleteCommentRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeleteCommentRequest._();

  factory DeleteCommentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteCommentRequest()..mergeFromBuffer(data, registry);
  factory DeleteCommentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteCommentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteCommentRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'item'),
      createEmptyInstance: DeleteCommentRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'id', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteCommentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteCommentRequest copyWith(void Function(DeleteCommentRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteCommentRequest))
          as DeleteCommentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteCommentRequest() / DeleteCommentRequest.new instead')
  static DeleteCommentRequest create() => DeleteCommentRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteCommentRequest._();
  @$core.override
  DeleteCommentRequest createEmptyInstance() => DeleteCommentRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteCommentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteCommentRequest>(
          DeleteCommentRequest.$_createMessage);
  static DeleteCommentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get id => $_getIZ(0);
  @$pb.TagNumber(1)
  set id($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
