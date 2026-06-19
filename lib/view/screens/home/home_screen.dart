import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../provider/controllers/home_controller.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_colors.dart';
import 'widgets/home_app_bar.dart';
import 'widgets/home_section_one.dart';
import 'widgets/home_section_two.dart';
import 'widgets/home_section_three.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeController>(
      builder: (context, controller, child) {
        return Scaffold(
          appBar: HomeAppBar(greeting: controller.greeting),
          backgroundColor: AppColors.background,
          body: controller.isLoading
              ? const Center(child: CircularProgressIndicator())
              : const SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: AppSpacing.md),
                      _HomeBody(),
                      SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    return Column(
      children: [
        HomeSectionOne(itemCount: controller.itemCount),
        const HomeSectionTwo(),
        HomeSectionThree(features: controller.features),
      ],
    );
  }
}
