import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';
import 'package:mobile_employee_self_service/widget/preview_image_gallery.dart';

class PreviewAttachment extends StatefulWidget {
  const PreviewAttachment(
      {Key key, this.lsDocuments, this.deleteCallBack, this.entry = true})
      : super(key: key);
  final List<MedicalClaimDocument> lsDocuments;
  final Function deleteCallBack;
  final bool entry;

  @override
  State<PreviewAttachment> createState() => _PreviewAttachmentState();
}

class _PreviewAttachmentState extends State<PreviewAttachment> {
  List<String> image = [];

  @override
  void initState() {
    initImage();
    super.initState();
  }

  initImage() {
    for (var x in widget.lsDocuments) {
      if (x.base64Document != null) image.add(x.base64Document);
      if (x.urlDocument != null) image.add(x.urlDocument);
    }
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
              title: Text(
                '',
                style: TextStyle(
                    color: Colors.white, fontSize: 13 * appData.fontValue()),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: PreviewImageGallery(
              entry: widget.entry,
              lsImage: image,
              deleteCallBack: (String image) {
                widget.deleteCallBack(image);
              },
              height: MediaQuery.of(context).orientation == Orientation.portrait
                  ? MediaQuery.of(context).size.height * 0.84
                  : MediaQuery.of(context).size.width * 0.84,
            )));
  }
}
