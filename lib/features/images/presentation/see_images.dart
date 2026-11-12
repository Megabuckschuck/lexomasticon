import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/images/image_search.dart';
import 'package:url_launcher/url_launcher.dart';

/// The See Images button on the Standard page. A tap fetches a row of
/// pictures of [word] from the web, each with its page title and site; a
/// second tap hides them. Tapping a picture shows it larger with a link to
/// its page. Nothing is saved: the pictures live only in memory while the
/// page is open.
class SeeImages extends StatefulWidget {
  const SeeImages({super.key, required this.word});

  final String word;

  /// Opens a picture's page in Safari; true when it opened. Tests swap it.
  @visibleForTesting
  static Future<bool> Function(Uri page) openPage = (page) =>
      launchUrl(page, mode: LaunchMode.externalApplication);

  @override
  State<SeeImages> createState() => _SeeImagesState();
}

class _SeeImagesState extends State<SeeImages> {
  bool _open = false;
  Future<List<FoundImage>>? _images;

  void _toggle() {
    setState(() {
      _open = !_open;
      final ImageSearch? search = context.read<ImageSearch?>();
      // Fetch on each open, so a dropped connection that came back is
      // picked up.
      // ignore() keeps an instant failure (offline) from counting as
      // unhandled before the FutureBuilder below listens; it still sees it.
      _images = _open && search != null
          ? (search.search(
              widget.word,
              count: context.designRead.layout.imageCount,
            )..ignore())
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy;
    final Future<List<FoundImage>>? images = _images;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        TextButton(
          key: UiKeys.imagesButton,
          onPressed: _toggle,
          child: Text(
            _open ? copy.entryImagesHide : copy.entryImagesButton,
            // The brief asks for the See Images text in the accent colour.
            style: context.styles.canopyLink.copyWith(
              color: design.accentColor,
            ),
          ),
        ),
        if (_open) ...<Widget>[
          SizedBox(height: design.spacing.entryTitleGap),
          if (images == null)
            _Notice(copy.imagesNeedKey)
          else
            FutureBuilder<List<FoundImage>>(
              future: images,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const CircularProgressIndicator.adaptive();
                }
                final List<FoundImage>? found = snap.data;
                if (snap.hasError || found == null) {
                  return _Notice(copy.imagesFailed);
                }
                if (found.isEmpty) {
                  return _Notice(copy.imagesNone);
                }
                return _Grid(found);
              },
            ),
        ],
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    key: UiKeys.imagesNotice,
    textAlign: TextAlign.center,
    style: context.styles.notice,
  );
}

/// Rows of square tiles across the page width, each with its page title
/// and site under it. As many tiles share a row as fit at the minimum tap
/// size; the rest wrap onto the next row.
class _Grid extends StatelessWidget {
  const _Grid(this.images);

  final List<FoundImage> images;

  @override
  Widget build(BuildContext context) {
    final double gap = context.design.spacing.chipGap;
    final double minTile = context.design.sizes.minTapTarget;
    return LayoutBuilder(
      key: UiKeys.imagesGrid,
      builder: (context, constraints) {
        final int perRow = ((constraints.maxWidth + gap) ~/ (minTile + gap))
            .clamp(1, images.length);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int start = 0; start < images.length; start += perRow) ...[
              if (start > 0) SizedBox(height: gap),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (int i = start; i < start + perRow; i++) ...<Widget>[
                    if (i > start) SizedBox(width: gap),
                    Expanded(
                      child: i < images.length
                          ? _Tile(images[i], key: UiKeys.imageTile(i))
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.image, {super.key});

  final FoundImage image;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    final int lines = design.layout.imageTitleMaxLines;
    return Semantics(
      button: true,
      label: image.title.isEmpty ? image.site : image.title,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () =>
            showDialog<void>(context: context, builder: (_) => _Detail(image)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AspectRatio(
              aspectRatio: 1,
              child: _Picture(image.thumbnail, fit: BoxFit.cover),
            ),
            SizedBox(height: design.spacing.entryTitleGap),
            if (image.title.isNotEmpty)
              Text(
                image.title,
                maxLines: lines,
                overflow: TextOverflow.ellipsis,
                style: styles.notice,
              ),
            if (image.site.isNotEmpty)
              Text(
                image.site,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: styles.notice.copyWith(color: design.accentColor),
              ),
          ],
        ),
      ),
    );
  }
}

class _Picture extends StatelessWidget {
  const _Picture(this.uri, {required this.fit});

  final Uri uri;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        context.design.sizes.familyBoxCornerRadius,
      ),
      child: Image.network(
        uri.toString(),
        fit: fit,
        // A picture that fails to load just leaves its tile empty.
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}

/// A tapped picture: larger, with its title, site and a link to its page.
class _Detail extends StatefulWidget {
  const _Detail(this.image);

  final FoundImage image;

  @override
  State<_Detail> createState() => _DetailState();
}

class _DetailState extends State<_Detail> {
  bool _openFailed = false;

  Future<void> _open(Uri page) async {
    bool opened;
    try {
      opened = await SeeImages.openPage(page);
    } on Exception {
      opened = false;
    }
    if (mounted) {
      setState(() => _openFailed = !opened);
    }
  }

  @override
  Widget build(BuildContext context) {
    final FoundImage image = widget.image;
    final design = context.design;
    final copy = design.copy;
    final Uri? page = image.page;
    return AlertDialog(
      key: UiKeys.imageDetail,
      backgroundColor: design.colors.background,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _Picture(image.thumbnail, fit: BoxFit.contain),
            SizedBox(height: design.spacing.paragraphGap),
            if (image.title.isNotEmpty)
              Text(image.title, style: context.styles.entryBody),
            if (image.site.isNotEmpty)
              Text(image.site, style: context.styles.entryMeta),
            if (_openFailed)
              Text(
                copy.imagesOpenFailed,
                key: UiKeys.imageOpenFailed,
                style: context.styles.notice,
              ),
          ],
        ),
      ),
      actions: <Widget>[
        if (page != null)
          TextButton(
            key: UiKeys.imageOpenSource,
            onPressed: () => _open(page),
            child: Text(
              copy.imagesOpenSource,
              style: context.styles.canopyLink.copyWith(
                color: design.accentColor,
              ),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(copy.imagesClose, style: context.styles.canopyLink),
        ),
      ],
    );
  }
}
