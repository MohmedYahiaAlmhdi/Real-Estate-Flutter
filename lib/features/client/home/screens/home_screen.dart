import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../controllers/home_controller.dart';
import '../widgets/apartment_card.dart';
import '../widgets/categories_list.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_hero_section.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.put(HomeController());

    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        return CustomScrollView(
          controller: controller.scrollController,
          slivers: [
            SliverAppBar(
              pinned: true,
              floating: true,
              backgroundColor: context.theme.scaffoldBackgroundColor,
              elevation: controller.isScrolled.value ? 2 : 0,
              titleSpacing: 0,
              toolbarHeight: 80,
              title: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: HomeAppBar(),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(70),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
                  child: const HomeSearchBar(),
                ),
              ),
            ),

            SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 10),

                const CategoriesList(),
                const SizedBox(height: 25),

                if (controller.searchController.text.isEmpty) ...[
                  SectionHeader(title: "exclusive_offers".tr),
                  const SizedBox(height: 15),
                  const HomeHeroSection(),
                  const SizedBox(height: 25),
                ],

                SectionHeader(
                  title: controller.searchController.text.isEmpty
                      ? "near_you".tr
                      : "${'search_results'.tr}(${controller.filteredApartments.length})",
                  showSeeAll: controller.searchController.text.isEmpty,
                ),
                const SizedBox(height: 15),
              ]),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              sliver: Obx(() {
                if (controller.filteredApartments.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.search_off,
                          size: 50,
                          color: Colors.grey,
                        ),
                        Text("no_results_found".tr),
                      ],
                    ).animate().fadeIn(),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final apartment = controller.filteredApartments[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: ApartmentCard(apartment: apartment)
                            .animate()
                            .fadeIn(delay: (index * 100).ms)
                            .slideY(begin: 0.1, end: 0),
                      );
                    },
                    childCount: controller.filteredApartments.length,
                  ),
                );
              }),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        );
      }),
    );
  }
}
