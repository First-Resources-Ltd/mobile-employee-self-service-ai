import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/helper/global.dart';

Widget rowText({
  String textLeft,
  String textRight,
  String text3 = '',
  IconData icon,
  TextStyle textRightStyle,
}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null)
            Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF187A95),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(icon, size: 13, color: Colors.white),
                )),
          if (icon != null)
            const SizedBox(
              width: 5,
            ),
          Text(
            '$textLeft :  ',
            style: TextStyle(
                fontSize: 15 * appData.fontValue(),
                fontWeight: FontWeight.bold,
                color: Colors.black),
          ),
          Expanded(
              child: Row(
            children: [
              const SizedBox(
                width: 5,
              ),
              Expanded(
                child: Text(
                  textRight ?? '-',
                  style: textRightStyle ??
                      TextStyle(fontSize: 15 * appData.fontValue()),
                ),
              ),
              Text(
                text3,
                style: TextStyle(
                    fontSize: 15 * appData.fontValue(), color: Colors.grey),
              ),
            ],
          ))
        ],
      ),
    );
