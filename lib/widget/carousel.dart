import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/widget/image_viewer.dart';

class Carousel extends StatefulWidget {
  // ignore: use_key_in_widget_constructors
  const Carousel(
      {this.images, this.child, this.autoScroll = true, this.scrollTimer = 3});
  final List<String> images;
  final Function child;
  final bool autoScroll;
  final int scrollTimer;
  @override
  _CarouselState createState() => _CarouselState();
}

class _CarouselState extends State<Carousel> {
  PageController pageController;
  int currentPage = 0;
  Timer timer;
  Timer onTapTimer;
  List<Color> color = [Colors.red, Colors.blue, Colors.yellow];
  @override
  void initState() {
    super.initState();
    // ignore: unnecessary_new
    pageController = new PageController(
      initialPage: currentPage,
      keepPage: false,
    );
    activateTimer();
  }

  void activateTimer() {
    if (widget.autoScroll) {
      timer = Timer.periodic(Duration(seconds: widget.scrollTimer), (time) {
        changePage();
      });
    }
  }

  void changePage() {
    if (currentPage >= widget.images.length)
      // ignore: curly_braces_in_flow_control_structures
      currentPage = 0;
    else
      // ignore: curly_braces_in_flow_control_structures
      currentPage++;

    pageController.animateToPage(currentPage,
        duration: const Duration(microseconds: 300),
        curve: Curves.easeInOutBack);
  }

  @override
  void dispose() {
    pageController.dispose();
    timer.cancel();
    if (onTapTimer != null) onTapTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void resetTimer() {
      timer.cancel();
      if (onTapTimer != null) if (onTapTimer.isActive) onTapTimer.cancel();
      onTapTimer = Timer(const Duration(seconds: 6), () {
        activateTimer();
      });
    }

    return GestureDetector(
      onPanDown: (dragInfo) {
        resetTimer();
      },
      onHorizontalDragStart: (dragStart) {
        resetTimer();
      },
      // ignore: avoid_unnecessary_containers
      child: Container(
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: <Widget>[
            PageView.builder(
                onPageChanged: (value) {
                  setState(() {
                    currentPage = value;
                  });
                },
                controller: pageController,
                itemCount: widget.images.length,
                itemBuilder: (context, index) => InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ImageViewer(
                                    image: widget.images[index],
                                    images: widget.images,
                                  )),
                        );
                      },
                      child:
                          Container(child: widget.child(widget.images[index])),
                    )),
          ],
        ),
      ),
    );
  }
}
