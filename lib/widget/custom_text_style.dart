import 'package:flutter/material.dart';

Widget customTextStyle(String text, {bool cutString = true, double fontSize = 13}) {
  if (text.contains('*')) {
    List<String> splitText = text.split('*').toList();
    // ignore: avoid_unnecessary_containers
    return Container(
      child: RichText(
          maxLines: cutString ? 2 : 100,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.justify,
          text: TextSpan(
            children: List<InlineSpan>.generate(splitText.length, (int index) {
              if (splitText[index].startsWith('b')) {
                return TextSpan(
                  text: splitText[index]
                      .replaceFirst('b', '')
                      .replaceFirst(' ', ''),
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                );
              } else if (splitText[index].startsWith('i')) {
                return TextSpan(
                  text: splitText[index]
                      .replaceFirst('i', '')
                      .replaceFirst(' ', ''),
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w300,
                    fontStyle: FontStyle.italic,
                    color: Colors.black,
                  ),
                );
              } else if (splitText[index].startsWith('u')) {
                return TextSpan(
                  text: splitText[index]
                      .replaceFirst('u', '')
                      .replaceFirst(' ', ''),
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w300,
                    decoration: TextDecoration.underline,
                    color: Colors.black,
                  ),
                );
              } else
              // ignore: curly_braces_in_flow_control_structures
              return TextSpan(
                text: splitText[index].replaceAll('<b>', '').replaceAll('<u>', '').replaceAll('<i>', ''),
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: splitText[index].contains('<b>')
                      ? FontWeight.bold
                      : FontWeight.w300,
                  decoration:splitText[index].contains('<u>') ?  TextDecoration.underline : TextDecoration.none,
                  fontStyle:splitText[index].contains('<i>') ?  FontStyle.italic : FontStyle.normal,
                  color: Colors.black,
                ),
              );
            }),
          )),
    );
  } else
    // ignore: curly_braces_in_flow_control_structures
    return Text(
      text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w300,
        color: Colors.black,
      ),
      textAlign: TextAlign.justify,
      maxLines: cutString ? 2 : 100,
      overflow: TextOverflow.ellipsis,
    );
}
