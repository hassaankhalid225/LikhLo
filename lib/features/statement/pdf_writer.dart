import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// A page picture, zlib-compressed 8-bit RGB.
class PdfPageImage {
  const PdfPageImage(this.width, this.height, this.compressedRgb);

  /// Drops the alpha channel of an opaque RGBA picture and compresses it.
  factory PdfPageImage.fromRgba(({int width, int height, Uint8List rgba}) p) {
    final rgb = Uint8List(p.width * p.height * 3);
    for (var i = 0, o = 0; o < rgb.length; i += 4) {
      rgb[o++] = p.rgba[i];
      rgb[o++] = p.rgba[i + 1];
      rgb[o++] = p.rgba[i + 2];
    }
    return PdfPageImage(
      p.width,
      p.height,
      Uint8List.fromList(ZLibCodec(level: 6).encode(rgb)),
    );
  }

  final int width;
  final int height;
  final Uint8List compressedRgb;
}

/// Writes a minimal PDF 1.4 file with one full-page A4 picture per page.
///
/// Pages are drawn by Flutter's own text engine, which handles names and
/// notes typed in any script, including right-to-left ones.
Uint8List writePdf(List<PdfPageImage> pages, {required String title}) {
  const width = 595.28, height = 841.89;
  final out = BytesBuilder();
  final offsets = <int>[];
  void text(String s) => out.add(latin1.encode(s));
  void object(int number, String body, [Uint8List? stream]) {
    assert(number == offsets.length + 1);
    offsets.add(out.length);
    text('$number 0 obj\n$body\n');
    if (stream != null) {
      text('stream\n');
      out.add(stream);
      text('\nendstream\n');
    }
    text('endobj\n');
  }

  text('%PDF-1.4\n');
  out.add([0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
  // Objects 1-3 are fixed; each page then uses three: page, content, image.
  int pageObject(int i) => 4 + i * 3;
  object(1, '<< /Type /Catalog /Pages 2 0 R >>');
  object(
    2,
    '<< /Type /Pages /Count ${pages.length} /Kids '
    '[${[for (var i = 0; i < pages.length; i++) '${pageObject(i)} 0 R'].join(' ')}] >>',
  );
  object(3, '<< /Title (${_escape(title)}) /Producer (LikhLo) >>');
  for (final (i, page) in pages.indexed) {
    final n = pageObject(i);
    object(
      n,
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 $width $height] '
      '/Resources << /XObject << /P ${n + 2} 0 R >> >> '
      '/Contents ${n + 1} 0 R >>',
    );
    final content = latin1.encode('q $width 0 0 $height 0 0 cm /P Do Q');
    object(n + 1, '<< /Length ${content.length} >>', content);
    object(
      n + 2,
      '<< /Type /XObject /Subtype /Image /Width ${page.width} '
      '/Height ${page.height} /ColorSpace /DeviceRGB /BitsPerComponent 8 '
      '/Filter /FlateDecode /Length ${page.compressedRgb.length} >>',
      page.compressedRgb,
    );
  }
  final xref = out.length;
  text('xref\n0 ${offsets.length + 1}\n0000000000 65535 f \n');
  for (final o in offsets) {
    text('${o.toString().padLeft(10, '0')} 00000 n \n');
  }
  text(
    'trailer\n<< /Size ${offsets.length + 1} /Root 1 0 R /Info 3 0 R >>\n'
    'startxref\n$xref\n%%EOF\n',
  );
  return out.takeBytes();
}

String _escape(String s) => s
    .replaceAll(RegExp(r'[^\x20-\x7E]'), '?')
    .replaceAllMapped(RegExp(r'[\\()]'), (m) => '\\${m[0]}');
