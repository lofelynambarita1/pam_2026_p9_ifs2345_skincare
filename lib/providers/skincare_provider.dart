import 'package:flutter/material.dart';
import '../data/models/skincare_model.dart';
import '../data/services/skincare_service.dart';

class SkincareProvider extends ChangeNotifier {
  List<SkincareRoutineModel> routines = [];
  int page = 1;
  bool isLoading = false;
  bool isGenerating = false;
  bool hasMore = true;
  String? errorMessage;

  void reset() {
    routines = [];
    page = 1;
    hasMore = true;
    errorMessage = null;
  }

  Future<void> fetchRoutines(String token) async {
    if (isLoading || !hasMore) return;

    isLoading = true;
    notifyListeners();

    try {
      final result = await SkincareService.getRoutines(token, page);
      final List data = result['data'];

      if (data.isEmpty) {
        hasMore = false;
      } else {
        routines.addAll(data.map((e) => SkincareRoutineModel.fromJson(e)).toList());
        page++;
      }
    } catch (e) {
      errorMessage = e.toString().replaceFirst("Exception: ", "");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<SkincareRoutineModel?> generateRoutine(
    String token, {
    required String skinType,
    required String skinConcerns,
    required String budget,
  }) async {
    isGenerating = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await SkincareService.generateRoutine(
        token,
        skinType: skinType,
        skinConcerns: skinConcerns,
        budget: budget,
      );
      final routine = SkincareRoutineModel.fromJson(result['data']);

      reset();
      await fetchRoutines(token);

      return routine;
    } catch (e) {
      errorMessage = e.toString().replaceFirst("Exception: ", "");
      return null;
    } finally {
      isGenerating = false;
      notifyListeners();
    }
  }

  Future<void> deleteRoutine(String token, int routineId) async {
    try {
      await SkincareService.deleteRoutine(token, routineId);
      routines.removeWhere((r) => r.id == routineId);
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString().replaceFirst("Exception: ", "");
      notifyListeners();
    }
  }
}
