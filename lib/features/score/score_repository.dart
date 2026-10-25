import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:rhythm_flux/core/constant/app_texts.dart';
import 'package:rhythm_flux/widgets/select_bpm_snack_bar.dart';

import '../../core/constant/api_config.dart';
import '../../utils/token_helper.dart';

class ScoreRepository {
   final Dio dio;
  final TokenHelper tokenHelper;
  ScoreRepository({required this.dio,required this.tokenHelper});
  Future<void> saveScore(int score) async {
    try {
      final response = await dio.post(
        ApiConfig.saveScore,
        data: {"score": score},
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
      }

    }
   on DioException catch (e){
     throw Exception("Something went wrong:${e.response?.data}");
   }
    catch (e) {
      throw Exception("Something went wrong:$e");
    }
  }

  Future<List<int>?> getScores(BuildContext context) async {
    try {
      List<int> allScores = [];
      final token = tokenHelper.tokenLocalGetter();
      final response = await dio.get(
        ApiConfig.getScore,
        data: {"accessToken": token},
      );
      if (response.statusCode == 200) {
        final score = response.data['userScores']['scores'];
        allScores = List<int>.from(score);
        return allScores;
      }
    } on DioException catch (e) {
      if(!context.mounted) return null;
     showBpmSnackBar(Icons.info, context, AppTexts.isError3, e.message ?? "Something went wrong.");
    }
    return null;
  }
}