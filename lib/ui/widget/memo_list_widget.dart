import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:simple_note/controller/memo_controller.dart';

import 'memo_dialog.dart';

class MemoListView extends StatelessWidget {
  MemoListView({super.key});

  final MemoController _memoController = Get.put(MemoController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_memoController.isLoading.value) {
        return Expanded(
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      if (_memoController.memos.isEmpty) {
        return Expanded(child: Center(child: Text('메모가 없습니다')));
      }

      return ListView.builder(
        shrinkWrap: true,
        itemCount: _memoController.memos.length,
        itemBuilder: (context, index) {
          final memo = _memoController.memos[index];
          return Card(
            margin: EdgeInsets.all(8),
            child: ListTile(
              title: Text(memo.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    memo.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '작성일: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(memo.createdAt)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
              onTap: () =>
                  showMemoEditDialog(memo, memoController: _memoController),
              onLongPress: () => showMemoDeleteDialog(
                  memo: memo, memoController: _memoController),
            ),
          );
        },
      );
    });
  }
}
