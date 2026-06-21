import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/citation.dart';

/// Renders a Story-format (1080x1920) image of a citation off-screen and
/// shares it via the system share sheet. Perfect for Instagram stories.
class ShareService {
  Future<void> shareCitation(Citation c, {Color? accent}) async {
    final bytes = await _renderImage(c, accent ?? const Color(0xFF6C63FF));
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/citation_${c.id}.png');
    await file.writeAsBytes(bytes);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: '"${c.citation}" — ${c.auteur}, ${c.oeuvre}',
    );
  }

  Future<List<int>> _renderImage(Citation c, Color accent) async {
    const size = Size(1080, 1920);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Gradient background
    final gradient = ui.Gradient.linear(
      Offset.zero,
      Offset(0, size.height),
      [accent.withValues(alpha: 0.35), Colors.black],
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..shader = gradient,
    );

    // Big quote mark
    final quoteMark = TextPainter(
      text: TextSpan(
        text: '❝',
        style: GoogleFonts.playfairDisplay(
          fontSize: 280,
          color: accent.withValues(alpha: 0.4),
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 160);
    quoteMark.paint(canvas, const Offset(80, 320));

    // Citation text
    final quote = TextPainter(
      text: TextSpan(
        text: c.citation,
        style: GoogleFonts.lora(
          fontSize: 64,
          color: Colors.white,
          height: 1.4,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w400,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 10,
    )..layout(maxWidth: size.width - 160);
    quote.paint(canvas, Offset(80, 320 + 280));

    // Author line
    final author = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: c.auteur,
            style: GoogleFonts.playfairDisplay(
              fontSize: 44,
              color: accent,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(
            text: '   ${c.oeuvre}',
            style: GoogleFonts.lora(
              fontSize: 32,
              color: Colors.white60,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 160);
    author.paint(canvas, Offset(80, size.height - 380));

    // Footer watermark
    final footer = TextPainter(
      text: TextSpan(
        text: 'Citations · Bac de Français 2026',
        style: GoogleFonts.lora(
          fontSize: 26,
          color: Colors.white38,
          letterSpacing: 2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 160);
    footer.paint(canvas, Offset(80, size.height - 140));

    final picture = recorder.endRecording();
    final img = await picture.toImage(size.width.toInt(), size.height.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }
}