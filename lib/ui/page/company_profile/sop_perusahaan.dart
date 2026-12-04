import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:mobile_employee_self_service/bloc/sop_perusahaan_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/sop_perusahaan_model.dart';
import 'package:mobile_employee_self_service/ui/page/company_profile/preview_sop.dart';

class SOPPerusahaan extends StatefulWidget {
  const SOPPerusahaan({Key key}) : super(key: key);

  @override
  State<SOPPerusahaan> createState() => _SOPPerusahaanState();
}

class _SOPPerusahaanState extends State<SOPPerusahaan> {
  TextEditingController textEditingController = TextEditingController();
  SOPPerusahaanBloc bloc = SOPPerusahaanBloc();

  @override
  void initState() {
    bloc.getSOPPerusahaan();
    super.initState();
  }

  Widget searchTextField() => TypeAheadFormField<DetailSOP>(
        keepSuggestionsOnLoading: false,
        textFieldConfiguration: TextFieldConfiguration(
            onChanged: (String val) {
              if (val.length >= 3) {
                bloc.searchSOP(val);
              }
            },
            controller: textEditingController,
            decoration: const InputDecoration(
              icon: Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(Icons.search),
              ),
              border: InputBorder.none,
              hintText: 'Cari SOP disini.',
              hintStyle: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold),
            )),
        direction: AxisDirection.down,
        hideOnEmpty: false,
        hideOnError: true,
        suggestionsCallback: (pattern) async {
          return await bloc.searchSOP(pattern);
        },
        itemBuilder: (context, DetailSOP suggestion) {
          return ListTile(
            title: Row(
              children: [
                Icon(
                  CupertinoIcons.doc_text,
                  color: kPrimaryColor,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    suggestion.namaSOP,
                    style: TextStyle(
                        fontSize: 15 * appData.fontValue(),
                        color: kPrimaryColor),
                  ),
                ),
              ],
            ),
          );
        },
        transitionBuilder: (context, suggestionsBox, controller) {
          return suggestionsBox;
        },
        onSuggestionSelected: (DetailSOP suggestion) async {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => PreviewSOP(detailSOP: suggestion)),
          );
        },
      );

  Widget searchBtn() => Container(
        height: 50,
        width: MediaQuery.of(context).size.width * 0.3,
        decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            color: kPrimaryColor),
        child: Center(
          child: Text(
            'Cari',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16 * appData.fontValue(),
                fontWeight: FontWeight.bold),
          ),
        ),
      );

  Widget search() => Container(
        margin: const EdgeInsets.only(top: 15, bottom: 15),
        alignment: Alignment.center,
        height: 50,
        width: MediaQuery.of(context).size.width * 0.9,
        decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            color: Colors.white,
            border: Border.all(color: kPrimaryColor)),
        child: Stack(
          children: [
            searchTextField(),
            // Positioned(right: 0, child: searchBtn())
          ],
        ),
      );

  Widget content(SOPDataModel data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(data.kategori,
              style: TextStyle(
                  color: kPrimaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 17)),
          const Divider(color: Colors.grey),
          MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: data.detailSOP.length,
              itemBuilder: (BuildContext context, int index) {
                return ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              PreviewSOP(detailSOP: data.detailSOP[index])),
                    );
                  },
                  leading: const Icon(
                    CupertinoIcons.doc_text,
                    color: Colors.black,
                  ),
                  title: Transform.translate(
                      offset: const Offset(-16, 0),
                      child: Text(
                        data.detailSOP[index].namaSOP,
                        style: TextStyle(
                          fontSize: 14 * appData.fontValue(),
                        ),
                      )),
                );
              },
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        color: Colors.white,
      ),
      child: Column(
        children: [
          search(),
          StreamBuilder<List<SOPDataModel>>(
              stream: bloc.lsSOPPerusahaanStream,
              builder: (context, snapshot) {
                switch (snapshot.connectionState) {
                  case ConnectionState.waiting:
                    return const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  default:
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else {
                      if (!snapshot.hasData) {
                        return const Center(child: Text('Tidak ada data'));
                      }
                      return Expanded(
                        child: MediaQuery.removePadding(
                          context: context,
                          removeTop: true,
                          child: ListView.builder(
                              itemCount: snapshot.data.length,
                              itemBuilder: ((context, index) =>
                                  content(snapshot.data[index]))),
                        ),
                      );
                    }
                }
              })
        ],
      ),
    );
  }
}
