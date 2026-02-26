import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vsmt_app/view/pages/client_overview_page.dart';
import 'package:vsmt_app/view/pages/main_page_viewmodel.dart';

class MainPage extends StatelessWidget {
  final MainPageViewmodel viewmodel = MainPageViewmodel();

  MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(161, 39, 39, 39),
      body: SizedBox.expand(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 2,
              child: ChangeNotifierProvider(
                create: (context) => viewmodel,
                child: Consumer<MainPageViewmodel>(
                  builder: (context, value, child) => _buildConfigList(context),
                ),
              ),
            ),
            VerticalDivider(),
            Expanded(flex: 7, child: ClientOverviewPage(viewmodel: viewmodel)),
          ],
        ),
      ),
    );
  }

  _buildConfigList(BuildContext context) {
    return ListView.builder(
      itemCount: viewmodel.getConfigsSize(),
      itemBuilder: (context, index) => _buildConfigListItem(context, index),
    );
  }

  _buildConfigListItem(BuildContext context, int index) {
    return SizedBox(
      height: 80,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          Text(
            viewmodel.getConifg(index).id,
            style: TextStyle(
              fontSize: 17,
              color: Color.fromARGB(255, 125, 166, 255),
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          TextButton(child: Text("Connect"), onPressed: () => {}),
        ],
      ),
    );
  }
}
