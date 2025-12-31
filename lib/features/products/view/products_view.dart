import 'package:ecommerce_supabase_admin/core/components/custom_circle_pro_ind.dart';
import 'package:ecommerce_supabase_admin/core/functions/build_custom_app_bar.dart';
import 'package:ecommerce_supabase_admin/core/functions/navigate_without_back.dart';
import 'package:ecommerce_supabase_admin/core/functions/show_msg.dart';
import 'package:ecommerce_supabase_admin/features/home/view/home_view.dart';
import 'package:ecommerce_supabase_admin/features/products/cubit/cubit/products_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/components/custom_product_card.dart';

class ProductsView extends StatelessWidget {
  const ProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProductsCubit()..getProducts(),
      child: BlocConsumer<ProductsCubit, ProductsState>(
        listener: (context, state) {
          // TODO: implement listener
          if (state is DeleteProductSuccess) {
            showMsg(context, "delete product successfully");
            navigateWithoutBack(context, HomeView());
          }
        },
        builder: (context, state) {
          ProductsCubit cubit = context.read<ProductsCubit>();
          return Scaffold(
            appBar: buildCustomAppBar(context, "products"),
            body: state is GetProductsLoading || state is DeleteProductLoading
                ? CustomCircleProgIndicator()
                : Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ListView.builder(
                      itemBuilder: (context, index) => CustomProductCard(
                        deleteProduct: () {
                          cubit.deleteProduct(
                            productId: cubit.products[index].productId!,
                          );
                        },
                        product: cubit.products[index],
                      ),
                      itemCount: cubit.products.length,
                    ),
                  ),
          );
        },
      ),
    );
  }
}
