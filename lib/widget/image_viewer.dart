import 'dart:convert';
// import 'dart:io';
import 'package:flutter/material.dart';
import 'package:native_pdf_view/native_pdf_view.dart';

class ImageViewer extends StatelessWidget {
  final String image;
  final List<String> images;
  // ignore: use_key_in_widget_constructors
  const ImageViewer({this.image, this.images});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(""), backgroundColor: Colors.black),
      // ignore: sized_box_for_whitespace
      body: Container(
          width: double.infinity,
          height: double.infinity,
          child:
              // PhotoView.customChild(
              //   child: Image.memory(base64Decode(image)),
              //   backgroundDecoration: const BoxDecoration(
              //     color: Colors.black,
              //   ),
              //   childSize: const Size(300, 300),
              //   minScale: PhotoViewComputedScale.contained * 0.8,
              //   maxScale: PhotoViewComputedScale.covered * 2,
              //   initialScale: PhotoViewComputedScale.contained * 1,
              //   basePosition: Alignment.center,
              // )
              PhotoViewGallery.builder(
            itemCount: images.length,
            builder: (context, index) {
              return PhotoViewGalleryPageOptions(
                imageProvider: MemoryImage(base64Decode(images[index])),
                minScale: PhotoViewComputedScale.contained * 0.8,
                maxScale: PhotoViewComputedScale.covered * 2,
              );
            },
            scrollPhysics: const BouncingScrollPhysics(),
            backgroundDecoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(20)),
              color: Theme.of(context).canvasColor,
            ),
            enableRotation: true,
            loadingBuilder: (context, event) => Center(
              child: SizedBox(
                width: 30.0,
                height: 30.0,
                child: CircularProgressIndicator(
                  backgroundColor: Colors.orange,
                  value: event == null
                      ? 0
                      : event.cumulativeBytesLoaded / event.expectedTotalBytes,
                ),
              ),
            ),
          )),
    );
  }
}
