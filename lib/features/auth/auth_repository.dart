import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:rhythm_flux/core/constant/app_texts.dart';
import 'package:rhythm_flux/utils/token_helper.dart';
import 'package:rhythm_flux/widgets/select_bpm_snack_bar.dart';

import '../../core/constant/api_config.dart';
import '../../utils/decode_token_details.dart';

class AuthRepository {
  final Dio dio;
  final TokenHelper tokenHelper;

  AuthRepository({required this.dio, required this.tokenHelper});

  Future<void> createAccount({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    try {
      final response = await dio.post(
        ApiConfig.createAccount,
        data: {"email": email, "password": password},
      );
      if (!context.mounted) return;
      if (response.statusCode == 201) {
        showBpmSnackBar(
          Icons.person_outline_sharp,
          context,
          AppTexts.isAccountCreated1,
          AppTexts.isAccountCreated2,
        );
      }
    } on DioException catch (e) {
      if (e.response != null) {
        showBpmSnackBar(
          Icons.error,
          context,
          AppTexts.isError3,
          e.response!.data,
        );
      } else {
        showBpmSnackBar(
          Icons.error,
          context,
          AppTexts.isError3,
          e.message ?? 'Something went wrong.',
        );
      }
    }
  }

  Future<bool?> login({required String email, required String password}) async {
    try {
      final response = await dio.post(
        ApiConfig.login,
        data: {"email": email, "password": password},
      );
      DecoderUtils.init();
      if (response.statusCode == 200) {
        // final VerifiedValue= DecoderUtils.decoder(response.data['user']['accessToken']);
        final isVerify = DecoderUtils.decoder(response.data['accessToken']);
        await DecoderUtils.isVerifySaver(isVerify);
        tokenHelper.tokenLocalSaver(response.data['accessToken']);
        tokenHelper.refreshTokenLocalSaver(
          response.data['user']['refreshToken'],
        );
        tokenHelper.userIdLocalSaver(response.data['user']['_id']);

        return true;
      }
    } on DioException catch (e) {
      throw Exception("Error in login:$e");
    }
    return null;
  }

  Future<bool> refreshAccessToken() async {
    try {
      final refreshToken = tokenHelper.refreshTokenLocalGetter();

      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      final response = await dio.post(
        ApiConfig.refreshToken,
        data: {"refreshToken": refreshToken},
      );

      if (response.statusCode != 200) {
        return false;
      }

      final newAccessToken = response.data['accessToken'];

      if (newAccessToken == null || newAccessToken.isEmpty) {
        return false;
      }

      await tokenHelper.tokenLocalSaver(newAccessToken);

      return true;
    } on DioException catch (e) {
      throw Exception('Something went wrong:${e.response?.data}');
    } catch (e) {
      throw Exception('Something went wrong:$e');
    }
  }
}
