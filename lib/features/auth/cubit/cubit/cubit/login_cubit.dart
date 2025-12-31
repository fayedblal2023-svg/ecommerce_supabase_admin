import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:ecommerce_supabase_admin/core/shared_pref.dart';
import 'package:meta/meta.dart';

import '../../../../../core/api_services.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

ApiServices _apiServices = ApiServices();

  Future<void> login(Map<String, dynamic> data) async {
    emit(LoginLoading());

    try {
      Response response = await _apiServices.login("token", data);
      if (response.statusCode == 200) {
        await SharedPref.saveToken(response.data["access_token"]);
        print(response.data["access_token"]);
        emit(LoginSuccess());
      } else {
        emit(LoginErorr(msgError: response.data["msg"]));
      }
    } catch (e) {
      print(e.toString());
      emit(LoginErorr(msgError: "Something Went Wrong, Please Try Again"));
    }
  }
}
