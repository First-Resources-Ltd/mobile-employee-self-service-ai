import 'package:flutter/material.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/ui/page/company_profile/company_profile.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';

class AboutUs extends StatefulWidget {
  const AboutUs({Key key}) : super(key: key);

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> with SingleTickerProviderStateMixin {
  TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: lightDecoration,
        child: Column(
          children: [
            const CustomAppBar(
              title: 'Tentang Perusahaan',
            ),
            Container(
              margin: const EdgeInsets.only(left: 15, right: 15),
              child: TabBar(
                isScrollable: true,
                unselectedLabelColor: Colors.white60,
                labelStyle: const TextStyle(fontSize: 16.0),
                labelColor: Colors.white,
                indicatorColor: Colors.white,
                tabs: const [
                  Tab(
                    text: 'SOP Perusahaan',
                  ),
                  Tab(
                    text: 'Profil Perusahaan',
                  ),
                ],
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
              ),
            ),
            Expanded(
              child: TabBarView(
                children: const [
                  // SOPPerusahaan(),
                  Center(
                      child: Text(
                    'Fitur ini sedang dalam pengembangan',
                    style: TextStyle(color: Colors.white),
                  )),

                  CompanyProfile()
                ],
                controller: _tabController,
              ),
            )
          ],
        ),
      ),
    );
  }
}
