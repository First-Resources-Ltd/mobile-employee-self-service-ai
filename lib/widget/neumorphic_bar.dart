import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';

class NeumorphicBar extends StatelessWidget {
  const NeumorphicBar(
      {Key key,
      @required this.width,
      @required this.height,
      @required this.value,
      @required this.text,
      this.value2 = 0.0,
      this.title,
      this.color})
      : super(key: key);

  final num width;
  final num height;
  final Widget title;

  /// Value from 1.0 to 0.0
  final double value;
  final double value2;

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final innerContainerWidth = width * 0.95;
    final innerContainerHeight = height * value * 0.96;
    final innerContainerHeight2 = height * value2 * 0.96;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        title,
        SizedBox(
          height: height.toDouble() * 0.7,
          width: width.toDouble() / 4,
          child: Stack(
            children: <Widget>[
              DugContainer(width: width, height: height),
              InnerContainer(
                  width: innerContainerWidth,
                  height: innerContainerHeight,
                  stackedHeight: innerContainerHeight2,
                  color: color),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          text,
          style: TextStyle(
              color: Colors.blueGrey[300], fontSize: 13 * appData.fontValue()),
        ),
      ],
    );
  }
}

class InnerContainer extends StatefulWidget {
  const InnerContainer({
    Key key,
    @required this.height,
    @required this.stackedHeight,
    @required this.width,
    this.color,
  }) : super(key: key);

  final num height;
  final num stackedHeight;
  final num width;
  final Color color;

  @override
  State<InnerContainer> createState() => _InnerContainerState();
}

class _InnerContainerState extends State<InnerContainer> {
  num height = 0.0;
  num stackedHeight = 0.0;
  num width = 0.0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      changeHeight();
      changeHeight2();
    });
  }

  void changeHeight() {
    height = widget.height * 600 / 896;
    setState(() {});
  }

  void changeHeight2() {
    stackedHeight = widget.stackedHeight * 600 / 896;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: AnimatedContainer(
              duration: const Duration(seconds: 1),
              height: height,
              width: widget.width * 85 / 414,
              decoration: BoxDecoration(
                borderRadius: stackedHeight == 0
                    ? BorderRadius.circular(95.0)
                    : const BorderRadius.only(
                        topLeft: Radius.circular(95),
                        topRight: Radius.circular(95)),
                color: widget.color ?? const Color.fromRGBO(235, 233, 232, 1),
                boxShadow: [
                  const BoxShadow(
                    offset: Offset(1.5, 1.5),
                    color: Colors.black38,
                    blurRadius: 2,
                  ),
                  BoxShadow(
                    offset: const Offset(-1.5, -1.5),
                    color: widget.color?.withOpacity(0.95) ??
                        Colors.white.withOpacity(0.85),
                    blurRadius: 2,
                  )
                ],
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 5.0),
            child: AnimatedContainer(
              duration: const Duration(seconds: 1),
              height: stackedHeight,
              width: widget.width * 85 / 414,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(95),
                    bottomRight: Radius.circular(95)),
                color: lateColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class DugContainer extends StatelessWidget {
  const DugContainer({
    Key key,
    @required this.height,
    @required this.width,
  }) : super(key: key);
  final num height;
  final num width;
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: height * 600 / 896,
        width: width * 100 / 414,
        decoration: BoxDecoration(
          boxShadow: const [
            BoxShadow(
              color: exteriorShadow,
              offset: Offset(0.0, 0.0),
            ),
            BoxShadow(
              color: interiorShadow,
              offset: Offset(0.0, 0.0),
              spreadRadius: -1.0,
              blurRadius: 2.0,
            ),
          ],
          borderRadius: BorderRadius.circular(100.0),
        ),
      ),
    );
  }
}

const interiorShadow = Colors.white;
const exteriorShadow = Color.fromRGBO(209, 207, 205, 1);
