import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:simple_note/database/database.dart';
import '../../controller/memo_controller.dart';

void showMemoEditDialog(MemoData? memo,
    {required MemoController memoController}) {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController contentController = TextEditingController();
  bool isEditMode = false; // 수정 모드 인지 체크

  /// 다이얼로그를 실행할 때 기존 메모 데이터가 있다면, 수정모드 진입
  if (memo != null) {
    isEditMode = true;
    titleController.text = memo.title;
    contentController.text = memo.content;
  }

  Get.dialog(AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    title: Text(isEditMode ? '메모 수정' : '메모 등록'),
    content: StatefulBuilder(
      builder: (context, setState) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 메모 제목 입력 필드
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: '메모 제목',
              ),
            ),
            SizedBox(
              height: 16,
            ),

            /// 메모 내용 입력 필드
            TextField(
              controller: contentController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: '메모 내용',
              ),
            ),
          ],
        );
      },
    ),
    actions: [
      TextButton(
          onPressed: () => Get.back(closeOverlays: true), child: Text('취소')),
      TextButton(
          onPressed: () => titleController.text.isNotEmpty &&
                  contentController.text.isNotEmpty
              ? applyEdit(isEditMode, titleController.text,
                  contentController.text, memoController, memo)
              : Get.snackbar('경고', '입력필드에 값을 입력해주세요'),
          child: Text('완료')),
    ],
  ));
}

void showMemoDeleteDialog(
    {required MemoData memo, required MemoController memoController}) {
  Get.dialog(AlertDialog(
    title: Text('메모 삭제'),
    content: Text('메모를 삭제 하시겠습니까?'),
    actions: [
      TextButton(
          onPressed: () => Get.back(closeOverlays: true), child: Text('취소')),
      TextButton(
          onPressed: () => applyDelete(memoController, memo.id),
          child: Text('삭제'))
    ],
  ));
}

Future<void> applyEdit(bool isEditMode, String title, String content,
    MemoController memoController, MemoData? memo) async {
  /// 메모 등록 & 수정
  if (!isEditMode) {
    // 새 메모 등록
    await memoController.addMemo(title: title, content: content);
  } else {
    // 메모 수정
    MemoData? updateRequestMemo = memo?.copyWith(
        title: title, content: content, createdAt: DateTime.now());
    await memoController.updateMemo(updateRequestMemo!);
  }
  Get.back(closeOverlays: true);
}

Future<void> applyDelete(MemoController memoController, id) async {
  /// 메모 삭제
  await memoController.deleteMemo(id);
  Get.back(closeOverlays: true);
}
