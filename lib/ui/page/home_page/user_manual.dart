import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mobile_employee_self_service/bloc/leave_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/canvas_model.dart';
import 'package:mobile_employee_self_service/ui/page/home_page/user_manual_view.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/indicator_align.dart';

class UserManualPage extends StatefulWidget {
  const UserManualPage({Key key}) : super(key: key);

  @override
  _UserManualPageState createState() => _UserManualPageState();
}

class _UserManualPageState extends State<UserManualPage> {
  List<CanvasModel> types = [];
  LeaveBloc bloc = LeaveBloc();
  int selectedType;
  PageController controller;
  GlobalKey<PageContainerState> key = GlobalKey();

  @override
  void initState() {
    super.initState();

    types.add(CanvasModel(
        code: 'C01',
        name: 'Login',
        imgUrl: 'assets/images/image10.jpg',
        documentUrl: 'assets/files/login.pdf'));

    types.add(CanvasModel(
        code: 'C02',
        name: 'Perjalanan Dinas',
        imgUrl: 'assets/images/image4.jpg',
        documentUrl: 'assets/files/business_trip.pdf'));

    types.add(CanvasModel(
        code: 'C03',
        name: 'Klaim Kesehatan',
        imgUrl: 'assets/images/image7.jpg',
        documentUrl: 'assets/files/medical_claim.pdf'));
    types.add(CanvasModel(
        code: 'C04',
        name: 'Off Management',
        imgUrl: 'assets/images/image6.jpg',
        documentUrl: 'assets/files/off_management.pdf'));
    types.add(CanvasModel(
        code: 'C05',
        name: 'Profile',
        imgUrl: 'assets/images/image1.jpg',
        documentUrl: 'assets/files/profile.pdf'));
    types.add(CanvasModel(
        code: 'C06',
        name: 'Rencana Pekerjaan',
        imgUrl: 'assets/images/image8.jpg',
        documentUrl: 'assets/files/to_do_list.pdf'));
    types.add(CanvasModel(
        code: 'C07',
        name: 'Tugas Luar Kantor',
        imgUrl: 'assets/images/image11.jpg',
        documentUrl: 'assets/files/work_outside.pdf'));
    types.add(CanvasModel(
        code: 'C02',
        name: 'Perjalanan Misi',
        imgUrl: 'assets/images/image4.jpg',
        documentUrl: 'assets/files/business_trip_misi.pdf'));
  }

  Widget cardUserManualWidget(CanvasModel type) => InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => UserManualViewer(
                    title: type.name, pdfUrl: type.documentUrl)),
          );
        },
        child: Container(
            height: MediaQuery.of(context).size.width * 0.29,
            width: MediaQuery.of(context).size.width * 0.29,
            margin: const EdgeInsets.fromLTRB(5, 10, 5, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black54,
                    offset: Offset(3.0, 3.0),
                    blurRadius: 5),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10)),
                        image: DecorationImage(
                            image: AssetImage(type.imgUrl), fit: BoxFit.cover)),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Center(
                    child: Text(
                      type.name,
                      maxLines: 2,
                      style: TextStyle(fontSize: 12 * appData.fontValue()),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            )),
      );

  @override
  Widget build(BuildContext context) {
    return Material(
        child: Container(
      height: MediaQuery.of(context).size.height,
      decoration: lightDecoration,
      child: Column(
        children: [
          const CustomAppBar(title: 'User Manual'),
          const SizedBox(height: 50),
          Wrap(
              direction: Axis.horizontal,
              children: List.generate(
                  types.length,
                  (index) => AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(seconds: 1),
                      child: SlideAnimation(
                          verticalOffset: 44.0,
                          child: FadeInAnimation(
                              child: cardUserManualWidget(types[index])))))),
        ],
      ),
    ));
  }
}
