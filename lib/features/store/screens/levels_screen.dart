import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/responsive_page_container.dart';
import '../../auth/logic/cubit/user_profile_cubit.dart';
import '../../auth/logic/cubit/user_profile_state.dart';
import '../data/mock_store_data.dart';
import '../utils/merchant_level_helper.dart';
import '../widgets/merchant_level_progress_card.dart';
import '../widgets/merchant_level_tier_card.dart';
import '../widgets/screen_back_header.dart';

/// Displays the merchant's current tier progress and all available tier benefits.
class LevelsScreen extends StatelessWidget {
  const LevelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final layout = ResponsiveLayout.of(context);

    return Scaffold(
      body: ResponsivePageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: layout.itemSpacing),
            ScreenBackHeader(
              title: context.tr('مستويات التجار', 'Merchant Levels'),
            ),
            SizedBox(height: layout.itemSpacing),
            Expanded(
              child: BlocBuilder<UserProfileCubit, UserProfileState>(
                builder: (context, profileState) {
                  final totalWithdrawn = profileState is UserProfileLoaded
                      ? profileState.user.totalWithdrawn
                      : 0.0;
                  final levelStatus =
                      MerchantLevelHelper.fromWithdrawals(totalWithdrawn);

                  return CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MerchantLevelProgressCard(
                              currentTierLabel: levelStatus.currentLevel.title,
                              nextTierLabel: levelStatus.nextTierLabel,
                              progress: levelStatus.progress,
                              currentSales: levelStatus.currentWithdrawals,
                              targetSales: levelStatus.nextTargetWithdrawals,
                              currencyLabel: MockStoreData.currencyLabel,
                            ),
                            SizedBox(height: layout.sectionSpacing),
                            Text(
                              context.tr(
                                'جميع المستويات والمزايا',
                                'All Levels & Benefits',
                              ),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            SizedBox(height: layout.smallSpacing),
                          ],
                        ),
                      ),
                      SliverPadding(
                        padding:
                            EdgeInsets.only(bottom: layout.listBottomPadding),
                        sliver: SliverList.separated(
                          itemCount: MockStoreData.merchantLevels.length,
                          separatorBuilder: (_, __) =>
                              SizedBox(height: layout.itemSpacing),
                          itemBuilder: (context, index) {
                            final level = MockStoreData.merchantLevels[index];
                            return MerchantLevelTierCard(
                              level: level,
                              currentLevelNumber:
                                  levelStatus.currentLevel.levelNumber,
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
