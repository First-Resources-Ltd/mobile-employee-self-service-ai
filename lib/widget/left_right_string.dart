import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/helper/global.dart';

Widget leftRightString(String left, String right, IconData icon, Color color,
        {FontWeight fontWeight}) =>
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 1,
          child: Row(
            children: [
              Container(
                  margin: const EdgeInsets.only(bottom: 5),
                  decoration: const BoxDecoration(
                    color: Color(0xFF187A95),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Icon(icon, size: 13, color: Colors.white),
                  )),
              const SizedBox(
                width: 5,
              ),
              Expanded(
                child: Text(
                  left,
                  maxLines: 2,
                  style: TextStyle(fontSize: 13 * appData.fontValue()),
                ),
              ),
            ],
          ),
        ),
        Expanded(
            flex: 1,
            child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  right ?? '',
                  maxLines: 20,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                      color: color,
                      fontWeight: fontWeight ?? FontWeight.normal,
                      fontSize: 13 * appData.fontValue()),
                )))
      ],
    );

Widget leftRightStringTap(String left, String right, IconData icon, Color color,
        {FontWeight fontWeight, Function callBack}) =>
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 1,
          child: Row(
            children: [
              Container(
                  margin: const EdgeInsets.only(bottom: 5),
                  decoration: const BoxDecoration(
                    color: Color(0xFF187A95),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Icon(icon, size: 13, color: Colors.white),
                  )),
              const SizedBox(
                width: 5,
              ),
              Expanded(
                child: Text(
                  left,
                  maxLines: 2,
                  style: TextStyle(fontSize: 13 * appData.fontValue()),
                ),
              ),
            ],
          ),
        ),
        Expanded(
            flex: 1,
            child: InkWell(
              onTap: callBack,
              child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    right ?? '',
                    maxLines: 5,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: color,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.bold,
                        fontSize: 13 * appData.fontValue()),
                  )),
            ))
      ],
    );
