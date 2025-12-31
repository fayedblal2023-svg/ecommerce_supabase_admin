import 'dart:developer';
import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:ecommerce_supabase_admin/core/api_services.dart';
import 'package:ecommerce_supabase_admin/core/sensitive_data.dart';
import 'package:ecommerce_supabase_admin/core/shared_pref.dart';
import 'package:ecommerce_supabase_admin/features/products/models/product_model.dart';
import 'package:meta/meta.dart';

part 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit() : super(ProductsInitial());
  final ApiServices _apiServices = ApiServices();
  List<ProductModel> products = [];
  Future<void> getProducts() async {
    emit(GetProductsLoading());
    try {
      String? token = await SharedPref.getToken();
      Response response = await _apiServices.getData("products_table", token);
      for (Map<String, dynamic> product in response.data) {
        products.add(ProductModel.fromJson(product));
      }
      print(response.data);
      emit(GetProductsSuccess());
    } catch (e) {
      emit(GetProductsError());
    }
  }

  // Future<void> uploadImage({
  //   required Uint8List image,
  //   required String imageName,
  //   required String bucketName,
  // }) async {
  //   emit(UploadImageLoading());
  //   const String _storageBaseUrl =
  //       "https://mgaxcczclcapdxjkxuoc.supabase.co/storage/v1/object";
  //   const apikey = anonKey;
  //   final String? token = await SharedPref.getToken();
  //   final String uploadUrl = "$_storageBaseUrl/$bucketName/$imageName";
  //   final Dio _dio = Dio();
  //   FormData formData = FormData.fromMap({
  //     "file": MultipartFile.fromBytes(image, filename: imageName),
  //   });
  //   try {
  //     Response response = await _dio.post(
  //       data: formData,
  //       uploadUrl,
  //       options: Options(
  //         headers: {
  //           "apikey": apikey,
  //           "Authorization": "Bearer $token",
  //           "Content-Type": "multipart/form-data",
  //         },
  //       ),
  //     );
  //     if (response.statusCode == 200) {
  //       print(response.data["key"]);
  //       emit(UploadImageSuccess());
  //     } else {
  //       emit(UploadImageError());
  //     }
  //   } catch (e) {
  //     print(e.toString());
  //     emit(UploadImageError());
  //   }
  // }
  String imageUrl = "";
  Future<void> uploadImage({
    required Uint8List image,
    required String imageName,
    required String bucketName,
  }) async {
    emit(UploadImageLoading());

    final String uploadUrl =
        "$baseUrl/storage/v1/object/$bucketName/$imageName";

    final String? token = await SharedPref.getToken();
    try {
      final response = await Dio().put(
        uploadUrl,
        data: image,
        options: Options(
          headers: {
            "apikey": anonKey,
            "Authorization": "Bearer $token",
            "Content-Type": "application/octet-stream",
          },
        ),
      );

      if (response.statusCode == 200) {
        imageUrl =
            "$baseUrl/storage/v1/object/$bucketName/$imageName?upsert=true";

        emit(UploadImageSuccess());
      } else {
        emit(UploadImageError());
      }
    } catch (e) {
      log(e.toString());
      emit(UploadImageError());
    }
  }

  Future<void> editProduct({
    required Map<String, dynamic> data,
    required String productId,
  }) async {
    emit(EditProductLoading());
    try {
      String? token = await SharedPref.getToken();
      Response response = await _apiServices.patchData(
        "products_table?product_id=eq.$productId",
        data,
        token,
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        emit(EditProductSuccess());
      } else {
        emit(EditProductError());
      }
    } catch (e) {
      emit(EditProductError());
    }
  }

  Future<void> deleteProduct({required String productId}) async {
    emit(DeleteProductLoading());

    try {
      String? token = await SharedPref.getToken();
      Response response = await _apiServices.deleteData(
        "products_table?product_id=eq.$productId",
        token,
      );
      emit(DeleteProductSuccess());
    } catch (e) {
      emit(DeleteProductError());
    }
  }

  Future<void> addProduct({required Map<String, dynamic> data}) async {
    emit(AddProductLoading());
    try {
      String? token = await SharedPref.getToken();
      await _apiServices.postData("products_table", data, token);
      emit(AddProductSuccess());
    } catch (e) {
      emit(EditProductError());
    }
  }
}
