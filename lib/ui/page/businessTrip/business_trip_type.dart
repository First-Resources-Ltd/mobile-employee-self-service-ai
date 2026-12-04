import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';

class BusinessTripType extends StatefulWidget {
  const BusinessTripType({Key key, this.tripType, this.lastLokasi})
      : super(key: key);
  final List<CanvasModel> tripType;
  final String lastLokasi;
  @override
  _BusinessTripTypeState createState() => _BusinessTripTypeState();
}

class _BusinessTripTypeState extends State<BusinessTripType> {
  LinearGradient unselectGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      const Color(0xFF78ffd6).withOpacity(0.1),
      const Color(0xFF007991),
    ],
  );

  LinearGradient disableGradient = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color.fromARGB(255, 145, 169, 174),
      Color.fromARGB(255, 97, 103, 110),
    ],
  );

  @override
  void initState() {
    super.initState();
  }

  Gradient gradient(CanvasModel canvas) {
    if (widget.lastLokasi == "OF01" && canvas.code == "DP") {
      return disableGradient;
    }
    return unselectGradient;
  }

  Widget cardType(CanvasModel canvas, int idx) => InkWell(
        onTap: () async {
          if (widget.lastLokasi == "OF01" && canvas.code == "DP") {
            Fluttertoast.showToast(
                msg: 'Anda tidak bisa melakukan tipe perjalanan ini');
          } else {
            Navigator.pop(context, canvas);
          }
        },
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(8),
          alignment: Alignment.center,
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            gradient: gradient(canvas),
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black54,
                  offset: Offset(3.0, 3.0),
                  blurRadius: 5),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Image.asset(canvas.imgUrl),
              ),
              Text(
                canvas.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white, fontSize: 12 * appData.fontValue()),
              )
            ],
          ),
        ),
      );

  Widget tripTypeWidget() => Wrap(
      direction: Axis.horizontal,
      children: List.generate(
          widget.tripType.length,
          (index) => AnimationConfiguration.staggeredList(
              position: index,
              duration: const Duration(seconds: 1),
              child: SlideAnimation(
                  verticalOffset: 44.0,
                  child: FadeInAnimation(
                      child: cardType(widget.tripType[index], index))))));

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(child: tripTypeWidget())));
  }
}
