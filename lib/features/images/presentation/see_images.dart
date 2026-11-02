import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/images/image_search.dart';

/// The See Images button on the Standard page. A tap fetches a row of
/// pictures of [word] from the web; a second tap hides them. Nothing is
/// saved: the pictures live only in memory while the page is open.
class SeeImages extends StatefulWidget {
  const SeeImages({super.key, required this.word});

  final String word;

  @override
  State<SeeImages> createState() => _SeeImagesState();
}

class _SeeImagesState extends State<SeeImages> {
  bool _open = false;
  Future<List<Uri>>? _images;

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
    final Future<List<Uri>>? images = _images;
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
            FutureBuilder<List<Uri>>(
              future: images,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const CircularProgressIndicator.adaptive();
                }
                final List<Uri>? found = snap.data;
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

/// One row of square tiles across the page width.
class _Grid extends StatelessWidget {
  const _Grid(this.images);

  final List<Uri> images;

  @override
  Widget build(BuildContext context) {
    final double gap = context.design.spacing.chipGap;
    final double radius = context.design.sizes.familyBoxCornerRadius;
    return Row(
      key: UiKeys.imagesGrid,
      children: <Widget>[
        for (int i = 0; i < images.length; i++) ...<Widget>[
          if (i > 0) SizedBox(width: gap),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: Image.network(
                  images[i].toString(),
                  fit: BoxFit.cover,
                  // A picture that fails to load just leaves its tile empty.
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
