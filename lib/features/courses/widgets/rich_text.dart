import 'package:flutter/material.dart';

class RichTextWidget extends StatelessWidget {
  final String text;
  final TextStyle? baseStyle;
  final TextAlign? textAlign;
  final int? maxLines;

  const RichTextWidget({
    super.key,
    required this.text,
    this.baseStyle,
    this.textAlign,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(children: _parse(text, baseStyle), style: baseStyle),
      textAlign: textAlign,
      maxLines: maxLines,
    );
  }

  List<InlineSpan> _parse(String input, TextStyle? style) {
    final colorTag = RegExp(
      r'\[(?:color=|color:)?(#[0-9A-Fa-f]{3,8}|red|blue|green|orange|purple|amber|teal|yellow)\]([\s\S]*?)\[\/(?:color|red|blue|green|orange|purple|amber|teal|yellow)\]',
      caseSensitive: false,
    );
    final match = colorTag.firstMatch(input);
    if (match != null) {
      return [
        ..._parse(input.substring(0, match.start), style),
        ..._parse(
          match.group(2)!,
          (style ?? const TextStyle()).copyWith(color: _color(match.group(1)!)),
        ),
        ..._parse(input.substring(match.end), style),
      ];
    }

    final markdown = RegExp(r'\*\*([\s\S]+?)\*\*|\*([^*\n]+)\*');
    final markdownMatch = markdown.firstMatch(input);
    if (markdownMatch == null) {
      return [TextSpan(text: input, style: style)];
    }

    final spans = <InlineSpan>[
      ..._parse(input.substring(0, markdownMatch.start), style),
    ];
    if (markdownMatch.group(1) != null) {
      spans.addAll(
        _parse(
          markdownMatch.group(1)!,
          (style ?? const TextStyle()).copyWith(fontWeight: FontWeight.bold),
        ),
      );
    } else {
      spans.addAll(
        _parse(
          markdownMatch.group(2)!,
          (style ?? const TextStyle()).copyWith(fontStyle: FontStyle.italic),
        ),
      );
    }
    spans.addAll(_parse(input.substring(markdownMatch.end), style));
    return spans;
  }

  Color _color(String name) {
    if (name.startsWith('#')) {
      var hex = name.substring(1);
      if (hex.length == 5) {
        hex = '${hex}0';
      }
      if (hex.length == 3) {
        hex = hex.split('').map((digit) => '$digit$digit').join();
      }
      if (hex.length == 6) {
        hex = 'FF$hex';
      }
      if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
    }

    switch (name.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      case 'orange':
        return Colors.orange;
      case 'purple':
        return Colors.purple;
      case 'amber':
        return Colors.amber;
      case 'teal':
        return Colors.teal;
      case 'yellow':
        return Colors.yellow;
      default:
        return Colors.black;
    }
  }
}
