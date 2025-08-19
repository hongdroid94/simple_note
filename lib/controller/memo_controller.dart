import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get/get.dart' hide Value;
import '../database/database.dart';
import 'package:drift/drift.dart' as drift show Value;

class MemoController extends GetxController {
  // method channel 정의 - Android의 특정 메서드를 호출하기 위한 채널
  static const MethodChannel _methodChannel =
      MethodChannel('com.example.method_channel');

  // event channel 정의 - Android에서 연속적인 데이터를 받기 위한 채널
  static const EventChannel _eventChannel =
      EventChannel('com.example.event_channel');

  StreamSubscription? _calcTimeThreadSubscription;

  late final AppDatabase _database; // drift 데이터 베이스
  final RxList<MemoData> _lstMemo = <MemoData>[].obs; // 메모 리스트
  final RxBool _isLoading = false.obs; // 데이터 로딩 상태
  final RxString _currentRealTime = ''.obs; // 실시간 시간

  /// getter
  List<MemoData> get memos => _lstMemo;
  RxBool get isLoading => _isLoading; // 데이터 로딩 상태 (getter)
  RxString get currentRealTime => _currentRealTime;

  @override
  void onInit() {
    super.onInit();
    _database = AppDatabase();
    loadCurrentTimeThread();
    loadMemos();
  }

  @override
  void onClose() {
    _calcTimeThreadSubscription?.cancel();
    _calcTimeThreadSubscription = null;
    _database.close();
    super.onClose();
  }

  /// 메모 리스트 조회
  Future loadMemos() async {
    try {
      _isLoading.value = true;
      final memos = await _database.getAllMemos();
      _lstMemo.assignAll(memos);
    } catch (e) {
      showToast('메모를 불러올 수 없습니다: $e');
      // Get.snackbar('에러', '메모를 불러올 수 없습니다: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  /// 메모 추가
  Future addMemo({required String title, required String content}) async {
    try {
      final memoCompanion = MemoTableCompanion(
          title: drift.Value(title),
          content: drift.Value(content),
          createdAt: drift.Value(DateTime.now()));
      await _database.insertMemo(memoCompanion);
      await loadMemos();
      showToast('메모가 추가 되었습니다');
      // Get.snackbar('성공', '메모가 추가 되었습니다');
    } catch (e) {
      showToast('메모 추가 실패');
      // Get.snackbar('실패', '메모 추가 실패: $e');
    }
  }

  /// 기존 메모 업데이트
  Future<void> updateMemo(MemoData memo) async {
    try {
      final updatedMemo = memo.copyWith(createdAt: DateTime.now());
      await _database.updateMemo(updatedMemo);
      await loadMemos();
      showToast('메모가 수정 되었습니다');
      // Get.snackbar('성공', '메모가 수정 되었습니다');
    } catch (e) {
      showToast('메모 수정 실패');
      // Get.snackbar('실패', '메모가 수정 실패: $e');
    }
  }

  /// 메모 삭제
  Future<void> deleteMemo(int id) async {
    try {
      await _database.deleteMemo(id);
      await loadMemos();
      showToast('메모가 삭제 되었습니다');
      // Get.snackbar('성공', '메모가 삭제 되었습니다');
    } catch (e) {
      showToast('메모 삭제 실패 $e');
      // Get.snackbar('실패', '메모 삭제 실패: $e');
    }
  }

  void loadCurrentTimeThread() {
    _calcTimeThreadSubscription = _eventChannel.receiveBroadcastStream().listen(
          (event) => _currentRealTime.value = event.toString(),
          onError: (error) => _currentRealTime.value = '현재시간 값 가져오기 실패',
          onDone: () => _currentRealTime.value = '스트림 완료',
        );
  }

  Future<void> showToast(String message) async {
    final Map<String, dynamic> arguments = {
      'message': message,
    };
    await _methodChannel.invokeMethod("showToast", arguments);
  }
}
