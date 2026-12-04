import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'dart:convert';

class ImageGallery extends StatefulWidget {
  // ignore: use_key_in_widget_constructors
  const ImageGallery(
      {this.imageCallBack,
      this.cameraCallBack,
      this.lsImage,
      this.entry,
      this.editorCallBack,
      this.selectCamera = true,
      this.selectGallery = true,
      this.height});
  final bool selectCamera;
  final bool selectGallery;
  final bool entry;
  final Function imageCallBack;
  final Function cameraCallBack;
  final Function editorCallBack;
  final List<String> lsImage;
  final double height;

  @override
  _ImageGalleryState createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<ImageGallery> {
  int _currentIndex = 0;
  PageController pageController;

  @override
  void initState() {
    pageController = PageController(initialPage: _currentIndex);
    super.initState();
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

    // ignore: deprecated_member_use
    Widget cameraBtn() => ElevatedButton(
        onPressed: widget.cameraCallBack,
        child: Row(
          children: <Widget>[
            const Icon(Icons.add_a_photo, color: Colors.white),
            const Padding(padding: EdgeInsets.all(5.0)),
            Text("Camera", style: Theme.of(context).textTheme.button)
          ],
        ));

    // ignore: deprecated_member_use
    Widget galleryBtn() => ElevatedButton(
        onPressed: widget.imageCallBack,
        child: Row(
          children: <Widget>[
            const Icon(Icons.photo_album, color: Colors.white),
            const Padding(padding: EdgeInsets.all(5.0)),
            Text("Gallery", style: Theme.of(context).textTheme.button)
          ],
        ));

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
                          child:
                              Image.memory(base64Decode(widget.lsImage[index])),
                        ),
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
                  // Positioned(
                  //     bottom: 0.5,
                  //     left: 0.5,
                  //     child: IconButton(
                  //       icon: Icon(Icons.fullscreen, color: Colors.white),
                  //       onPressed: () {
                  //         Navigator.push(
                  //             context,
                  //             MaterialPageRoute(
                  //                 builder: (context) => ImageViewer(
                  //                     fileUrl:
                  //                         widget.lsImage[_currentIndex].path)));
                  //       },
                  //     )),
                  if (widget.entry)
                    Positioned(
                        bottom: 20,
                        right: 0.5,
                        child: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.white),
                          onPressed: () {
                            deleteImage();
                          },
                        )),
                ],
              ));

    Widget makeEntryButton() => Column(
          children: <Widget>[
            Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
              widget.selectCamera ? cameraBtn() : Container(),
              const Padding(
                padding: EdgeInsets.all(5.0),
              ),
              widget.selectGallery ? galleryBtn() : Container()
            ]),
            const SizedBox(height: 5)
          ],
        );

    return Column(
      children: <Widget>[
        if (widget.entry) makeEntryButton(),
        imageCarousel(),
      ],
    );
  }
}
