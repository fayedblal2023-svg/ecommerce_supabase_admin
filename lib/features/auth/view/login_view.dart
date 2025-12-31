import 'package:ecommerce_supabase_admin/core/components/custom_search_field.dart';
import 'package:ecommerce_supabase_admin/core/functions/build_custom_app_bar.dart';
import 'package:ecommerce_supabase_admin/core/functions/navigate_without_back.dart';
import 'package:ecommerce_supabase_admin/features/auth/cubit/cubit/cubit/login_cubit.dart';
import 'package:ecommerce_supabase_admin/features/home/view/home_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/components/custom_elevated_button.dart';
import '../../../core/functions/show_msg.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

final TextEditingController emailController = TextEditingController();
final TextEditingController passwordController = TextEditingController();
    final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

class _LoginViewState extends State<LoginView> {
  
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(),
      child: BlocConsumer<LoginCubit, LoginState>(
        listener: (context, state) {
          // TODO: implement listener
          if (state is LoginSuccess) {
            navigateWithoutBack(context, HomeView());
          }
          if (state is LoginErorr) {
            showMsg(context, state.msgError);

          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: buildCustomAppBar(
              context,
              "Login As An Admin",
              isBackButton: false,
            ),
            body: Padding(
              padding: const EdgeInsets.all(8.0),
              child:state is LoginLoading?CircularProgressIndicator(): Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomField(labelText: "Email", controller: emailController),
                    const SizedBox(height: 20),
                    CustomField(
                      labelText: "Password",
                      controller: passwordController,
                      isPassword: true,
                      onPressed: () {},
                    ),
                    const SizedBox(height: 20),
                    CustomElevatedButton(
                      onPressed: () {
                        if(_formKey.currentState!.validate()){
                          context.read<LoginCubit>().login({"email":emailController.text,
                          "password":passwordController.text}
                          );
                        }
                      },
                      child: const Text('Login'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
