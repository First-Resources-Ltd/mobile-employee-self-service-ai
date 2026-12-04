import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

class PreviewImageGallery extends StatefulWidget {
  // ignore: use_key_in_widget_constructors
  const PreviewImageGallery(
      {this.imageCallBack,
      this.lsImage,
      this.height,
      this.entry,
      this.deleteCallBack});
  final Function imageCallBack;
  final Function deleteCallBack;
  final List<String> lsImage;
  final double height;
  final bool entry;

  @override
  _PreviewImageGalleryState createState() => _PreviewImageGalleryState();
}

class _PreviewImageGalleryState extends State<PreviewImageGallery> {
  int _currentIndex = 0;
  PageController pageController;

  @override
  void initState() {
    pageController = PageController(initialPage: _currentIndex);
    super.initState();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void onPageChanged(int index) {
      setState(() {
        _currentIndex = index;
      });
    }

    void deleteImage() async {
      widget.lsImage.removeAt(_currentIndex);
      final max = widget.lsImage.length;
      if (_currentIndex + 1 > max) _currentIndex = max - 1;
      if (max == 0) _currentIndex = 0;
      setState(() {});
    }

    Widget imageCarousel() => Container(
        decoration: const BoxDecoration(
          color: Colors.black,
        ),
        constraints: BoxConstraints.expand(
          height: widget.height ?? MediaQuery.of(context).size.height * 0.3,
        ),
        child: widget.lsImage.isEmpty
            ? Center(
                child: Text("No Images",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 13 * appData.fontValue())))
            : Stack(
                alignment: Alignment.bottomRight,
                children: <Widget>[
                  PhotoViewGallery.builder(
                    scrollPhysics: const BouncingScrollPhysics(),
                    builder: (BuildContext context, int index) {
                      return PhotoViewGalleryPageOptions.customChild(
                        // ignore: sized_box_for_whitespace
                        child: Container(
                            width: 300,
                            height: 230,
                            // child: Image.file(File.fromUri(
                            //     Uri.file(widget.lsImage[index].path)))
                            child: Image.network(
                              widget.lsImage[index],
                              errorBuilder: (context, u, s) => Image.memory(
                                  base64Decode(widget.lsImage[index])),
                            )),
                        childSize: const Size(300, 300),
                        initialScale: PhotoViewComputedScale.contained * 0.8,
                        minScale: PhotoViewComputedScale.contained *
                            (0.5 + index / 10),
                        maxScale: PhotoViewComputedScale.covered * 1.1,
                        //: index.toString(),
                      );
                    },
                    itemCount: widget.lsImage.length,
                    // loadingChild: CircularProgressIndicator(),
                    backgroundDecoration: const BoxDecoration(
                      color: Colors.black,
                    ),
                    pageController: pageController,
                    onPageChanged: onPageChanged,
                  ),
                  Container(
                    padding: const EdgeInsets.all(10.0),
                    child: Text(
                      "Image ${_currentIndex + 1} of ${widget.lsImage.length}",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 13 * appData.fontValue()),
                    ),
                  ),
                  if (widget.entry)
                    Positioned(
                        bottom: 20,
                        right: 0.5,
                        child: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.white),
                          onPressed: () {
                            widget
                                .deleteCallBack(widget.lsImage[_currentIndex]);
                            deleteImage();
                          },
                        )),
                ],
              ));

    return Column(
      children: <Widget>[
        imageCarousel(),
      ],
    );
  }
}
