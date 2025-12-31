import 'dart:developer';
import 'dart:typed_data';

import 'package:ecommerce_supabase_admin/core/components/cache_image.dart';
import 'package:ecommerce_supabase_admin/core/components/custom_elevated_button.dart';
import 'package:ecommerce_supabase_admin/core/components/custom_search_field.dart';
import 'package:ecommerce_supabase_admin/core/functions/build_custom_app_bar.dart';
import 'package:ecommerce_supabase_admin/core/functions/navigate_without_back.dart';
import 'package:ecommerce_supabase_admin/core/functions/pick_image.dart';
import 'package:ecommerce_supabase_admin/core/functions/show_msg.dart';
import 'package:ecommerce_supabase_admin/features/home/view/home_view.dart';
import 'package:ecommerce_supabase_admin/features/products/cubit/cubit/products_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../products/models/product_model.dart';

class AddProductView extends StatefulWidget {
  const AddProductView({super.key});

  @override
  State<AddProductView> createState() => _AddProductViewState();
}

class _AddProductViewState extends State<AddProductView> {
  String selectedValue = "الأعشاب";
  String discount = "10";
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _newPriceController = TextEditingController();
  final TextEditingController _oldPriceController = TextEditingController();
  final TextEditingController _productDescriptionController =
      TextEditingController();

  Uint8List? _selectedImage;
  String _imageName = "imageName";
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProductsCubit(),
      child: BlocConsumer<ProductsCubit, ProductsState>(
        listener: (context, state) {
          // TODO: implement listener
          if (state is AddProductSuccess) {
            showMsg(context, "product added successfully");
            navigateWithoutBack(context, HomeView());
          }
        },
        builder: (context, state) {
          ProductsCubit cubit = context.read<ProductsCubit>();
          return Scaffold(
            appBar: buildCustomAppBar(context, "Add Product"),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      DropdownMenu(
                        onSelected: (String? value) {
                          setState(() {
                            selectedValue = value ?? "الأعشاب";
                          });
                        },
                        initialSelection: selectedValue,
                        dropdownMenuEntries: const [
                          DropdownMenuEntry(value: "الأعشاب", label: "الأعشاب"),
                          DropdownMenuEntry(value: "التوابل", label: "التوابل"),
                        ],
                      ),
                      SizedBox(width: 20),
                      Column(
                        children: [
                          Text("sale"),
                          SizedBox(height: 10),
                          Text("${discount} %"),
                        ],
                      ),
                      Column(
                        children: [
                          _selectedImage != null
                              ? Image.memory(
                                  _selectedImage!,
                                  height: 200,
                                  width: 300,
                                )
                              : const CacheImage(
                                  url:
                                      "https://sharkiatoday.com/wp-content/uploads/2016/08/htqg-5-jhfg-hpvwd-ugd-ih-td-lfp.jpg",
                                  width: 300,
                                  height: 300,
                                ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              CustomElevatedButton(
                                onPressed: () async {
                                  await pickImage().then((value) {
                                    if (value != null) {
                                      setState(() {
                                        _imageName = value.files.first.name;
                                        Uint8List? bytes =
                                            value.files.first.bytes;
                                        _selectedImage = bytes;
                                      });
                                    }
                                  });
                                },
                                child: const Icon(Icons.image),
                              ),
                              const SizedBox(width: 10),
                              CustomElevatedButton(
                                onPressed: state is UploadImageLoading
                                    ? null
                                    : () async {
                                        if (_selectedImage != null) {
                                          await cubit.uploadImage(
                                            image: _selectedImage!,
                                            imageName: _imageName,
                                            bucketName: "images",
                                          );
                                        }
                                      },
                                child: const Icon(Icons.upload_file_rounded),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 60),
                  CustomField(
                    labelText: "product Name",
                    controller: _productNameController,
                  ),
                  const SizedBox(height: 10),
                  CustomField(
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^(\d+)?\.?\d{0,2}'),
                      ),
                    ],
                    labelText: "New Price(after discount)",
                    controller: _newPriceController,
                    onChanged: (String val) {
                      if (_oldPriceController.text.isEmpty || val.isEmpty)
                        return;
                      double x =
                          (double.parse(_oldPriceController.text) -
                              double.parse(val)) /
                          double.parse(_oldPriceController.text) *
                          100;
                      setState(() {
                        discount = x.round().toString();
                      });
                      log(discount.toString());
                    },
                  ),
                  const SizedBox(height: 10),
                  CustomField(
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^(\d+)?\.?\d{0,2}'),
                      ),
                    ],
                    labelText: "Old Price(before discount)",
                    controller: _oldPriceController,
                  ),
                  const SizedBox(height: 10),
                  CustomField(
                    labelText: "product Description",
                    controller: _productDescriptionController,
                  ),
                  const SizedBox(height: 40),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: CustomElevatedButton(
                      onPressed: state is UploadImageLoading
                          ? null
                          : () async {
                              cubit.addProduct(
                                data: {
                                  "product_name": _productNameController.text,
                                  "price": _newPriceController.text,
                                  "old_price": _oldPriceController.text,
                                  "sale": discount,
                                  "description":
                                      _productDescriptionController.text,
                                  "category": selectedValue,
                                  "image_url": cubit.imageUrl,
                                },
                              );
                            },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: const Text("Add"),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _newPriceController.dispose();
    _oldPriceController.dispose();
    _productDescriptionController.dispose();
    super.dispose();
  }
}
