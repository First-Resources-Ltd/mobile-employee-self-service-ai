import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/helper/global.dart';

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({Key key, this.title, this.iconButton}) : super(key: key);
  final String title;
  final IconButton iconButton;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.1,
      padding: const EdgeInsets.only(left: 20, right: 20, top: 30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.keyboard_arrow_left_outlined,
                      color: Colors.white)),
              const SizedBox(
                width: 5,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(title,
                    style: TextStyle(
                        fontSize: 17 * appData.fontValue(),
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
            ],
          ),
          if (iconButton != null) iconButton
        ],
      ),
    );
  }
}
