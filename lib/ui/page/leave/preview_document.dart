import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/widget/preview_image_gallery.dart';

class PreviewDocument extends StatefulWidget {
  const PreviewDocument(
      {Key key, this.base64Document, this.deleteCallBack, this.entry = true})
      : super(key: key);
  final String base64Document;
  final Function deleteCallBack;
  final bool entry;

  @override
  State<PreviewDocument> createState() => _PreviewDocumentState();
}

class _PreviewDocumentState extends State<PreviewDocument> {
  List<String> image = [];

  @override
  void initState() {
    initImage();
    super.initState();
  }

  initImage() {
    image.add(widget.base64Document);
    setState(() {});
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(
              backgroundColor: kPrimaryColor,
              elevation: 0,
              title: const Text(
                '',
                style: TextStyle(color: Colors.white),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: PreviewImageGallery(
              entry: widget.entry,
              lsImage: image,
              height: MediaQuery.of(context).orientation == Orientation.portrait
                  ? MediaQuery.of(context).size.height * 0.84
                  : MediaQuery.of(context).size.width * 0.84,
            )));
  }
}
