import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/database.dart';
import '../../domain/ledger.dart';
import '../../domain/money.dart';
import '../../l10n/app_localizations.dart';
import 'pdf_writer.dart';
import 'statement_data.dart';

const _pageWidth = 595.0, _pageHeight = 842.0, _margin = 40.0;
// 200 dots per inch.
const _scale = 200 / 72;
const _ink = Color(0xFF1B1B1F), _grey = Color(0xFF5B5E66);
const _line = Color(0xFFC9CCD3), _shade = Color(0xFFF0F2F6);

/// Draws a statement and returns the finished PDF file.
class StatementRenderer {
  StatementRenderer({
    required this.l10n,
    required this.person,
    required this.data,
    required this.currency,
    required this.createdDay,
  });

  final AppLocalizations l10n;
  final Person person;
  final StatementData<Entry> data;
  final String currency;
  final int createdDay;

  String _day(int day) => formatDay(day, l10n.localeName);
  double get _contentWidth => _pageWidth - 2 * _margin;

  // Date, details, gave, received, balance.
  static const _columns = [78.0, 157.0, 90.0, 90.0, 100.0];
  static const _pad = 5.0;

  TextPainter _text(
    String text,
    double width, {
    double size = 9.5,
    Color color = _ink,
    FontWeight weight = FontWeight.w400,
    TextAlign align = TextAlign.start,
    int? maxLines,
  }) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: latinFont,
        fontFamilyFallback: fontFallback,
        fontSize: size,
        height: 1.45,
        color: color,
        fontWeight: weight,
      ),
    ),
    textDirection: TextDirection.ltr,
    textAlign: align,
    maxLines: maxLines,
    ellipsis: maxLines == null ? null : '…',
  )..layout(minWidth: width, maxWidth: width);

  double _columnLeft(int index) =>
      _margin + _columns.take(index).fold(0.0, (a, b) => a + b);

  _Row _row(
    List<String> cells, {
    FontWeight weight = FontWeight.w400,
    Color? balanceColor,
    bool shaded = false,
  }) {
    final painters = [
      for (final (i, c) in cells.indexed)
        _text(
          c,
          _columns[i] - 2 * _pad,
          size: 9,
          weight: weight,
          align: i < 2 ? TextAlign.start : TextAlign.end,
          color: i == 4 && balanceColor != null ? balanceColor : _ink,
        ),
    ];
    final height =
        painters.map((p) => p.height).reduce((a, b) => a > b ? a : b) +
        2 * _pad;
    return _Row(painters, height, shaded);
  }

  String _money(int paisa) => formatMoney(paisa, currency);

  Color _sideColor(int balance) => switch (sideOf(balance)) {
    BalanceSide.get => LedgerColors.light.get,
    BalanceSide.give => LedgerColors.light.give,
    BalanceSide.settled => _ink,
  };

  // First person, because the reader is usually the other person.
  String _balance(int balance) => balance == 0
      ? l10n.settled
      : '${_money(balance)}\n${balance > 0 ? l10n.stmtGet : l10n.stmtGive}';

  Future<Uint8List> render() async {
    final header = _headerBlocks();
    final tableHead = _row(
      [l10n.date, l10n.stmtDetails, l10n.iGave, l10n.iReceived, l10n.balance],
      weight: FontWeight.w700,
      shaded: true,
    );
    final rows = <_Row>[
      _row(
        [_day(data.fromDay), l10n.stmtOpening, '', '', _balance(data.opening)],
        weight: FontWeight.w600,
        balanceColor: _sideColor(data.opening),
      ),
      for (final r in data.rows)
        _row([
          _day(r.line.day),
          [
            if (r.line.isSettlement) l10n.settlementLabel,
            ?r.line.note,
            if (r.line.dueDay case final due?) l10n.dueOn(_day(due)),
          ].join('\n'),
          r.line.kind == EntryKind.gave ? _money(r.line.amountPaisa) : '',
          r.line.kind == EntryKind.received ? _money(r.line.amountPaisa) : '',
          _balance(r.balanceAfter),
        ], balanceColor: _sideColor(r.balanceAfter)),
      _row(
        [
          '',
          l10n.stmtTotals,
          _money(data.totalGave),
          _money(data.totalReceived),
          '',
        ],
        weight: FontWeight.w700,
        shaded: true,
      ),
      _row(
        [_day(data.toDay), l10n.stmtClosing, '', '', _balance(data.closing)],
        weight: FontWeight.w700,
        balanceColor: _sideColor(data.closing),
        shaded: true,
      ),
    ];

    // Split into pages before drawing, so the page count is known.
    const bottom = _pageHeight - _margin - 30;
    final headerHeight = header.fold(0.0, (h, p) => h + p.height) + 16;
    final pages = <List<_Row>>[[]];
    var y = _margin + headerHeight + tableHead.height;
    for (final row in rows) {
      if (y + row.height > bottom && pages.last.isNotEmpty) {
        pages.add([]);
        y = _margin + tableHead.height;
      }
      pages.last.add(row);
      y += row.height;
    }

    final images = <PdfPageImage>[];
    for (final (i, pageRows) in pages.indexed) {
      final rgba = await _drawPage(
        header: i == 0 ? header : const [],
        rows: [tableHead, ...pageRows],
        page: i + 1,
        total: pages.length,
      );
      images.add(await compute(PdfPageImage.fromRgba, rgba));
    }
    for (final r in [tableHead, ...rows]) {
      r.dispose();
    }
    for (final p in header) {
      p.dispose();
    }
    return writePdf(images, title: 'LikhLo statement');
  }

  List<TextPainter> _headerBlocks() => [
    _text(
      l10n.statementTitle,
      _contentWidth,
      size: 20,
      weight: FontWeight.w700,
    ),
    _text(
      '${l10n.stmtFor}: ${person.name}',
      _contentWidth,
      size: 13,
      weight: FontWeight.w600,
    ),
    if (person.phone case final phone?)
      _text('${l10n.stmtPhone}: \u2066$phone\u2069', _contentWidth, size: 10.5),
    _text(
      '${l10n.stmtPeriod}: '
      '${l10n.stmtRange(_day(data.fromDay), _day(data.toDay))}',
      _contentWidth,
      size: 10.5,
    ),
    _text(
      '${l10n.stmtCreated}: ${_day(createdDay)}',
      _contentWidth,
      size: 10.5,
      color: _grey,
    ),
  ];

  Future<({int width, int height, Uint8List rgba})> _drawPage({
    required List<TextPainter> header,
    required List<_Row> rows,
    required int page,
    required int total,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(_scale);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _pageWidth, _pageHeight),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    var y = _margin;
    for (final p in header) {
      p.paint(canvas, Offset(_margin, y));
      y += p.height;
    }
    if (header.isNotEmpty) y += 16;

    final rule = Paint()
      ..color = _line
      ..strokeWidth = 0.7;
    for (final row in rows) {
      if (row.shaded) {
        canvas.drawRect(
          Rect.fromLTWH(_margin, y, _contentWidth, row.height),
          Paint()..color = _shade,
        );
      }
      for (final (i, cell) in row.cells.indexed) {
        cell.paint(canvas, Offset(_columnLeft(i) + _pad, y + _pad));
      }
      y += row.height;
      canvas.drawLine(
        Offset(_margin, y),
        Offset(_pageWidth - _margin, y),
        rule,
      );
    }

    final footer = _text(
      l10n.stmtFooter,
      _contentWidth - 90,
      size: 8,
      color: _grey,
      maxLines: 1,
    );
    final number = _text(
      l10n.pageOf(page, total),
      90,
      size: 8,
      color: _grey,
      align: TextAlign.end,
    );
    const footerY = _pageHeight - _margin - 6;
    footer.paint(canvas, const Offset(_margin, footerY));
    number.paint(canvas, const Offset(_pageWidth - _margin - 90, footerY));
    footer.dispose();
    number.dispose();

    final width = (_pageWidth * _scale).round();
    final height = (_pageHeight * _scale).round();
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    picture.dispose();
    final bytes = await image.toByteData();
    image.dispose();
    return (width: width, height: height, rgba: bytes!.buffer.asUint8List());
  }
}

class _Row {
  const _Row(this.cells, this.height, this.shaded);
  final List<TextPainter> cells;
  final double height;
  final bool shaded;

  void dispose() {
    for (final c in cells) {
      c.dispose();
    }
  }
}
