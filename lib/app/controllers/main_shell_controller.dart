import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainShellController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void setIndex(int index) {
    if (index != currentIndex.value) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    currentIndex.value = index;
  }

  void switchToChat() => setIndex(1);
}
