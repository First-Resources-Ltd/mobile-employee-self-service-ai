import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/model/business_trip_claim_model.dart';
import 'package:mobile_employee_self_service/widget/preview_image_gallery.dart';

class PreviewFile extends StatefulWidget {
  const PreviewFile({Key key, this.claimAttachment}) : super(key: key);
  final List<BusinessTripClaimAttachment> claimAttachment;

  @override
  State<PreviewFile> createState() => _PreviewFileState();
}

class _PreviewFileState extends State<PreviewFile> {
  List<String> base64Image = [];

  @override
  void initState() {
    initImage();
    super.initState();
  }

  initImage() {
    for (var x in widget.claimAttachment) {
      base64Image.add(x.attachment);
    }
    setState(() {});
  }

  void deleteImage(int idx) async {
    widget.claimAttachment.removeAt(idx);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(
              backgroundColor: kPrimaryColor,
              elevation: 0,
              title: const Text(
                'Preview File',
                style: TextStyle(color: Colors.white),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: PreviewImageGallery(
              entry: true,
              lsImage: base64Image,
              deleteCallBack: (val) {
                deleteImage(val);
              },
              height: MediaQuery.of(context).orientation == Orientation.portrait
                  ? MediaQuery.of(context).size.height * 0.84
                  : MediaQuery.of(context).size.width * 0.84,
            )));
  }
}
