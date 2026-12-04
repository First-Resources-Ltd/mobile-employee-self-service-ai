import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/helper/global.dart';

Widget button(
        {String text,
        Function btnCallback,
        Color color,
        Color textColor,
        Icon icon,
        double fontSize}) =>
    // ignore: deprecated_member_use
    RaisedButton(
        color: color,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) icon,
            if (icon != null)
              const SizedBox(
                width: 5,
              ),
            Text(text,
                style: TextStyle(
                    color: textColor ?? Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: fontSize ?? 14 * appData.fontValue())),
          ],
        ),
        onPressed: btnCallback);
