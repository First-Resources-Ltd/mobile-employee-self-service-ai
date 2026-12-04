import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/ui/login/components/text_field_container.dart';

class RoundedPasswordField extends StatelessWidget {
  final Function onPressed;
  final bool obscureText;
  final ValueChanged<String> onChanged;
  const RoundedPasswordField({
    Key key,
    this.onPressed,
    this.obscureText,
    this.onChanged
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFieldContainer(
      child: TextField(
        obscureText: obscureText,
        cursorColor: kPrimaryColor,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: "Password",
          icon: Icon(
            Icons.lock,
            color: kPrimaryColor,
          ),
          suffixIcon: IconButton(
            onPressed: (){
              onPressed(obscureText);
            },
            icon: const Icon(Icons.visibility),
            // Icons.visibility,
            color: kPrimaryColor,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
