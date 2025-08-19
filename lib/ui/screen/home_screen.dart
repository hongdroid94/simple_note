import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:simple_note/controller/memo_controller.dart';
import 'package:simple_note/ui/widget/memo_dialog.dart';

import '../widget/memo_list_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.title});

  final String title;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final memoController = Get.put(MemoController()); // controller 인스턴스 주입

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Obx(
        () => Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                memoController.currentRealTime.value,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            MemoListView(),
          ],
        )
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            showMemoEditDialog(null, memoController: memoController),
        tooltip: 'add memo',
        child: const Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
