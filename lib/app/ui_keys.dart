import 'package:flutter/foundation.dart';

/// Stable keys for widget tests. Literal-exempt by design.
abstract final class UiKeys {
  static const Key canopy = ValueKey<String>('canopy');
  static const Key flavourText = ValueKey<String>('flavourText');
  static const Key title = ValueKey<String>('title');
  static const Key tagline = ValueKey<String>('tagline');
  static const Key centerStage = ValueKey<String>('centerStage');
  static const Key searchBubble = ValueKey<String>('searchBubble');
  static const Key searchField = ValueKey<String>('searchField');
  static const Key searchNotice = ValueKey<String>('searchNotice');
  static const Key groundLayer = ValueKey<String>('groundLayer');
  static const Key homeAnchor = ValueKey<String>('homeAnchor');
  static const Key exitButton = ValueKey<String>('exitButton');
  static const Key navBack = ValueKey<String>('navBack');
  static const Key navForward = ValueKey<String>('navForward');
  static const Key poetryButton = ValueKey<String>('poetryButton');
  static const Key sideExit = ValueKey<String>('sideExit');
  static const Key extrasButton = ValueKey<String>('extrasButton');
  static const Key extrasPage = ValueKey<String>('extrasPage');
  static const Key extrasEmpty = ValueKey<String>('extrasEmpty');
  static const Key extraView = ValueKey<String>('extraView');
  static Key extraItem(String asset) => ValueKey<String>('extra.$asset');
  static const Key poetryPage = ValueKey<String>('poetryPage');
  static const Key poetryAppTitle = ValueKey<String>('poetryAppTitle');
  static const Key poetrySeedField = ValueKey<String>('poetrySeedField');
  static const Key poetrySeedLoading = ValueKey<String>('poetrySeedLoading');
  static const Key poetryWordsCredit = ValueKey<String>('poetryWordsCredit');
  static const Key poetrySceneField = ValueKey<String>('poetrySceneField');
  static const Key poetryThemeField = ValueKey<String>('poetryThemeField');
  static const Key poetryMeaningField = ValueKey<String>('poetryMeaningField');
  static const Key poetryStyle = ValueKey<String>('poetryStyle');
  static const Key poetryCustomStyleField = ValueKey<String>(
    'poetryCustomStyleField',
  );
  static const Key poetryWrite = ValueKey<String>('poetryWrite');
  static const Key poetryWriting = ValueKey<String>('poetryWriting');
  static const Key poetryPoem = ValueKey<String>('poetryPoem');
  static const Key poetryShapeBox = ValueKey<String>('poetryShapeBox');
  static const Key poetryNoteBox = ValueKey<String>('poetryNoteBox');
  static const Key poetryNoteRetry = ValueKey<String>('poetryNoteRetry');
  static const Key poetryUnavailable = ValueKey<String>('poetryUnavailable');
  static const Key poetryCheckAgain = ValueKey<String>('poetryCheckAgain');
  static const Key poetryDetails = ValueKey<String>('poetryDetails');
  static const Key poetryError = ValueKey<String>('poetryError');
  static Key poetryTone(String name) => ValueKey<String>('poetryTone.$name');
  static Key poetryStyleOption(String name) =>
      ValueKey<String>('poetryStyle.$name');
  static const Key entryCounter = ValueKey<String>('entryCounter');
  static const Key recentWordsButton = ValueKey<String>('recentWordsButton');
  static const Key entryScroll = ValueKey<String>('entryScroll');
  static const Key entryTitle = ValueKey<String>('entryTitle');
  static const Key entryPartOfSpeech = ValueKey<String>('entryPartOfSpeech');
  static const Key entryDefinition = ValueKey<String>('entryDefinition');
  static const Key entryRelated = ValueKey<String>('entryRelated');
  static const Key worksButton = ValueKey<String>('worksButton');
  static const Key worksView = ValueKey<String>('worksView');
  static const Key worksButtonTop = ValueKey<String>('worksButtonTop');
  static const Key editorialFlag = ValueKey<String>('editorialFlag');
  static const Key definitionsMatrix = ValueKey<String>('definitionsMatrix');
  static const Key continuumTrail = ValueKey<String>('continuumTrail');
  static const Key morseGrid = ValueKey<String>('morseGrid');
  static const Key translationRows = ValueKey<String>('translationRows');
  static const Key designPanel = ValueKey<String>('designPanel');
  static const Key designPanelReset = ValueKey<String>('designPanelReset');
  static const Key designPanelDone = ValueKey<String>('designPanelDone');
  static const Key addWords = ValueKey<String>('addWords');
  static const Key importReport = ValueKey<String>('importReport');
  static const Key imagesButton = ValueKey<String>('imagesButton');
  static const Key imagesGrid = ValueKey<String>('imagesGrid');
  static const Key imagesNotice = ValueKey<String>('imagesNotice');
  static const Key imageDetail = ValueKey<String>('imageDetail');
  static const Key imageOpenSource = ValueKey<String>('imageOpenSource');
  static const Key imageOpenFailed = ValueKey<String>('imageOpenFailed');
  static Key imageTile(int i) => ValueKey<String>('imageTile:$i');

  static Key canopyLink(String id) => ValueKey<String>('canopyLink:$id');

  static Key suggestion(String id) => ValueKey<String>('suggestion:$id');

  static Key recentWord(String word) => ValueKey<String>('recentWord:$word');

  /// A link word button (link rows, Continuum Trail), by link target.
  static Key link(String target) => ValueKey<String>('link:$target');

  /// The i-th With The Works section (an open one, or a folded accordion).
  static Key worksSection(int i) => ValueKey<String>('worksSection:$i');

  static Key worksAccordion(int i) => ValueKey<String>('worksAccordion:$i');

  /// A Design Panel control, by its override path (e.g. `copy.tagline`).
  static Key designControl(List<String> path) =>
      ValueKey<String>('designControl:${path.join('.')}');
}
