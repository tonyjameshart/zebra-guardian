import 'dart:convert';
import 'dart:typed_data';

import 'package:dart_pdf_reader/dart_pdf_reader.dart';

/// Minimal PDF text extraction aimed at portal printouts (MyChart and
/// similar generated PDFs). It walks each page's content streams,
/// decodes the shown text through the fonts' ToUnicode CMaps (these
/// PDFs use CID fonts that print one glyph per show operation), and
/// returns the text as lines, split where the layout starts a new
/// line. Simple fonts without a CMap fall back to Latin-1 bytes.
///
/// This is deliberately not a general PDF engine: no rendering, no
/// images, no form fields. If a PDF uses a structure it cannot read,
/// it returns whatever lines it could recover, possibly none, and the
/// caller treats an empty or unrecognized result as "not a supported
/// document" rather than guessing.
Future<List<String>> extractPdfLines(Uint8List bytes) async {
  final doc = await PDFParser(ByteStream(bytes)).parse();
  final pages = await (await doc.catalog).getPages();
  final lines = <String>[];
  for (var i = 0; i < pages.pageCount; i++) {
    lines.addAll(await _pageLines(pages.getPageAtIndex(i)));
  }
  return lines;
}

Future<List<String>> _pageLines(PDFPageObjectNode page) async {
  final resolver = page.objectResolver;
  final fonts = await _pageFonts(page);
  final streams = await page.contentStreams;
  if (streams == null) return const [];
  final out = <String>[];
  for (final stream in streams) {
    final data = await stream.read(resolver);
    out.addAll(_ContentText(latin1.decode(data), fonts).lines());
  }
  return out;
}

/// Font resource name -> ToUnicode CMap, or null for a simple font.
Future<Map<String, Map<int, String>?>> _pageFonts(
  PDFPageObjectNode page,
) async {
  final resolver = page.objectResolver;
  final result = <String, Map<int, String>?>{};
  final resObj = page.getOrInherited<PDFObject>(PDFNames.resources);
  if (resObj == null) return result;
  final resources = await resolver.resolve<PDFDictionary>(resObj);
  final fontObj = resources?[PDFNames.font];
  if (fontObj == null) return result;
  final fontDict = await resolver.resolve<PDFDictionary>(fontObj);
  if (fontDict == null) return result;
  for (final entry in fontDict.entries.entries) {
    final font = await resolver.resolve<PDFDictionary>(entry.value);
    if (font == null) continue;
    result[entry.key.value] = await _fontCMap(resolver, font);
  }
  return result;
}

Future<Map<int, String>?> _fontCMap(
  ObjectResolver resolver,
  PDFDictionary font,
) async {
  var toUnicode = font[const PDFName('ToUnicode')];
  if (toUnicode == null) {
    final descendants = font[const PDFName('DescendantFonts')];
    if (descendants != null) {
      final array = await resolver.resolve<PDFArray>(descendants);
      if (array != null && array.isNotEmpty) {
        final child = await resolver.resolve<PDFDictionary>(array[0]);
        toUnicode = child?[const PDFName('ToUnicode')];
      }
    }
  }
  if (toUnicode == null) return null;
  final stream = await resolver.resolve<PDFStreamObject>(toUnicode);
  if (stream == null) return null;
  final text = utf8.decode(
    await stream.read(resolver),
    allowMalformed: true,
  );
  return parseToUnicodeCMap(text);
}

/// Parses the bfchar and bfrange sections of a ToUnicode CMap into a
/// code -> string map. Exposed for fixture tests.
Map<int, String> parseToUnicodeCMap(String cmapText) {
  final map = <int, String>{};

  Iterable<String> sections(String begin, String end) sync* {
    var from = 0;
    while (true) {
      final start = cmapText.indexOf(begin, from);
      if (start < 0) return;
      final stop = cmapText.indexOf(end, start);
      if (stop < 0) return;
      yield cmapText.substring(start + begin.length, stop);
      from = stop + end.length;
    }
  }

  final pair = RegExp(r'<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>');
  for (final section in sections('beginbfchar', 'endbfchar')) {
    for (final m in pair.allMatches(section)) {
      map[_hexToInt(m.group(1)!)] = _hexToUtf16(m.group(2)!);
    }
  }

  final hexToken = RegExp(r'<([0-9A-Fa-f]+)>');
  for (final section in sections('beginbfrange', 'endbfrange')) {
    for (final rawLine in section.split('\n')) {
      final line = rawLine.trim();
      if (!line.startsWith('<')) continue;
      final bracket = line.indexOf('[');
      if (bracket < 0) {
        final tokens = hexToken.allMatches(line).toList();
        if (tokens.length < 3) continue;
        final lo = _hexToInt(tokens[0].group(1)!);
        final hi = _hexToInt(tokens[1].group(1)!);
        final dst = _hexToUtf16(tokens[2].group(1)!);
        for (var code = lo; code <= hi && code - lo < 10000; code++) {
          map[code] = _offsetUtf16(dst, code - lo);
        }
      } else {
        final head = hexToken.allMatches(line.substring(0, bracket)).toList();
        if (head.length < 2) continue;
        final lo = _hexToInt(head[0].group(1)!);
        final values = hexToken
            .allMatches(line.substring(bracket))
            .map((m) => _hexToUtf16(m.group(1)!))
            .toList();
        for (var j = 0; j < values.length; j++) {
          map[lo + j] = values[j];
        }
      }
    }
  }
  return map;
}

int _hexToInt(String hex) => int.parse(hex, radix: 16);

String _hexToUtf16(String hex) {
  final units = <int>[];
  final padded = hex.length.isOdd ? '0$hex' : hex;
  for (var i = 0; i + 1 < padded.length; i += 2) {
    units.add(int.parse(padded.substring(i, i + 2), radix: 16));
  }
  // CMap destinations are UTF-16BE: byte pairs are code units.
  final codeUnits = <int>[];
  for (var i = 0; i + 1 < units.length; i += 2) {
    codeUnits.add((units[i] << 8) | units[i + 1]);
  }
  if (codeUnits.isEmpty && units.isNotEmpty) return String.fromCharCodes(units);
  return String.fromCharCodes(codeUnits);
}

String _offsetUtf16(String value, int offset) {
  if (offset == 0) return value;
  final units = value.codeUnits.toList();
  if (units.isEmpty) return value;
  units[units.length - 1] += offset;
  return String.fromCharCodes(units);
}

/// Tokenizes one content stream and rebuilds its text lines.
class _ContentText {
  _ContentText(this.content, this.fonts);

  final String content;
  final Map<String, Map<int, String>?> fonts;

  final List<String> _lines = [];
  final StringBuffer _line = StringBuffer();
  final List<Object> _operands = [];
  String? _fontName;

  List<String> lines() {
    var i = 0;
    final n = content.length;
    while (i < n) {
      final c = content[i];
      if (_isWhitespace(c)) {
        i++;
      } else if (c == '%') {
        while (i < n && content[i] != '\n' && content[i] != '\r') {
          i++;
        }
      } else if (c == '(') {
        final parsed = _literalString(i);
        _operands.add(parsed.bytes);
        i = parsed.next;
      } else if (c == '<') {
        if (i + 1 < n && content[i + 1] == '<') {
          final end = content.indexOf('>>', i + 2);
          i = end < 0 ? n : end + 2;
        } else {
          final parsed = _hexString(i);
          _operands.add(parsed.bytes);
          i = parsed.next;
        }
      } else if (c == '[') {
        final parsed = _array(i);
        _operands.add(parsed.items);
        i = parsed.next;
      } else if (c == '/') {
        var j = i + 1;
        while (j < n && !_isDelimiter(content[j])) {
          j++;
        }
        _operands.add(_Name(content.substring(i + 1, j)));
        i = j;
      } else if (c == ']' || c == '>') {
        i++;
      } else {
        var j = i;
        while (j < n && !_isDelimiter(content[j])) {
          j++;
        }
        final token = content.substring(i, j);
        i = j;
        final number = double.tryParse(token);
        if (number != null) {
          _operands.add(number);
        } else {
          _operator(token);
        }
      }
    }
    _newline();
    return _lines;
  }

  void _operator(String op) {
    switch (op) {
      case 'Tf':
        for (final o in _operands) {
          if (o is _Name) _fontName = o.value;
        }
      case 'Tj':
        _show(_lastBytes());
      case 'TJ':
        final arr = _lastArray();
        if (arr != null) {
          for (final item in arr) {
            if (item is Uint8List) _show(item);
          }
        }
      case 'Tm':
        _newline();
      case 'Td' || 'TD':
        final nums = _operands.whereType<double>().toList();
        if (nums.length >= 2 && nums[1] != 0) _newline();
      case 'T*':
        _newline();
      case "'":
        _newline();
        _show(_lastBytes());
      case '"':
        _newline();
        _show(_lastBytes());
      case 'ET':
        _newline();
    }
    _operands.clear();
  }

  void _show(Uint8List? bytes) {
    if (bytes == null) return;
    final cmap = _fontName == null ? null : fonts[_fontName];
    if (cmap == null) {
      _line.write(latin1.decode(bytes));
      return;
    }
    for (var j = 0; j + 1 < bytes.length; j += 2) {
      final text = cmap[(bytes[j] << 8) | bytes[j + 1]];
      if (text != null) _line.write(text);
    }
  }

  void _newline() {
    final text = _line.toString().trimRight();
    if (text.trim().isNotEmpty) _lines.add(text);
    _line.clear();
  }

  Uint8List? _lastBytes() {
    for (final o in _operands.reversed) {
      if (o is Uint8List) return o;
    }
    return null;
  }

  List<Object>? _lastArray() {
    for (final o in _operands.reversed) {
      if (o is List<Object>) return o;
    }
    return null;
  }

  ({Uint8List bytes, int next}) _literalString(int start) {
    final bytes = <int>[];
    var i = start + 1;
    var depth = 1;
    while (i < content.length && depth > 0) {
      final c = content[i];
      if (c == '\\' && i + 1 < content.length) {
        final esc = content[i + 1];
        switch (esc) {
          case 'n':
            bytes.add(10);
            i += 2;
          case 'r':
            bytes.add(13);
            i += 2;
          case 't':
            bytes.add(9);
            i += 2;
          case '(' || ')' || '\\':
            bytes.add(esc.codeUnitAt(0));
            i += 2;
          case '\n':
            i += 2;
          case '\r':
            i += 2;
            if (i < content.length && content[i] == '\n') i++;
          default:
            if (_isOctal(esc)) {
              var value = 0;
              var count = 0;
              var j = i + 1;
              while (j < content.length &&
                  count < 3 &&
                  _isOctal(content[j])) {
                value = value * 8 + (content[j].codeUnitAt(0) - 48);
                j++;
                count++;
              }
              bytes.add(value & 0xFF);
              i = j;
            } else {
              bytes.add(esc.codeUnitAt(0));
              i += 2;
            }
        }
      } else if (c == '(') {
        depth++;
        bytes.add(c.codeUnitAt(0));
        i++;
      } else if (c == ')') {
        depth--;
        if (depth > 0) bytes.add(c.codeUnitAt(0));
        i++;
      } else {
        bytes.add(c.codeUnitAt(0) & 0xFF);
        i++;
      }
    }
    return (bytes: Uint8List.fromList(bytes), next: i);
  }

  ({Uint8List bytes, int next}) _hexString(int start) {
    final digits = StringBuffer();
    var i = start + 1;
    while (i < content.length && content[i] != '>') {
      if (!_isWhitespace(content[i])) digits.write(content[i]);
      i++;
    }
    var hex = digits.toString();
    if (hex.length.isOdd) hex = '${hex}0';
    final bytes = <int>[];
    for (var j = 0; j + 1 < hex.length; j += 2) {
      bytes.add(int.parse(hex.substring(j, j + 2), radix: 16));
    }
    return (bytes: Uint8List.fromList(bytes), next: i + 1);
  }

  ({List<Object> items, int next}) _array(int start) {
    final items = <Object>[];
    var i = start + 1;
    while (i < content.length && content[i] != ']') {
      final c = content[i];
      if (c == '(') {
        final parsed = _literalString(i);
        items.add(parsed.bytes);
        i = parsed.next;
      } else if (c == '<' && !(i + 1 < content.length && content[i + 1] == '<')) {
        final parsed = _hexString(i);
        items.add(parsed.bytes);
        i = parsed.next;
      } else if (_isWhitespace(c)) {
        i++;
      } else {
        var j = i;
        while (j < content.length && !_isDelimiter(content[j])) {
          j++;
        }
        final number = double.tryParse(content.substring(i, j));
        if (number != null) items.add(number);
        i = j == i ? i + 1 : j;
      }
    }
    return (items: items, next: i + 1);
  }

  static bool _isWhitespace(String c) =>
      c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\f' || c == '\x00';

  static bool _isDelimiter(String c) =>
      _isWhitespace(c) ||
      c == '(' ||
      c == ')' ||
      c == '<' ||
      c == '>' ||
      c == '[' ||
      c == ']' ||
      c == '/' ||
      c == '%';

  static bool _isOctal(String c) {
    final u = c.codeUnitAt(0);
    return u >= 48 && u <= 55;
  }
}

class _Name {
  const _Name(this.value);
  final String value;
}
