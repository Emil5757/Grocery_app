import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../models/review_model.dart';

/// Mock reviews shown under every product (no backend yet). Reviews the user
/// writes are added on top by `ReviewCubit`.
abstract final class ReviewData {
  static const List<ReviewModel> demo = [
    ReviewModel(
      name: 'Ronti Jordan',
      avatar: AppAssets.avatarRonti,
      avatarBackground: AppColors.avatarPink,
      date: '12 Days ago',
      rating: 5,
      text: 'Everything arrived fresh and well packed, and the courier was right on time. Will order again.',
    ),
    ReviewModel(
      name: 'Jenilliya Cartoos',
      avatar: AppAssets.avatarJenilliya,
      avatarBackground: AppColors.avatarPeach,
      date: '25 Dec, 2020',
      rating: 5,
      text: 'Good prices and the vegetables were better than at my local market. Delivery took a little longer than shown.',
    ),
    ReviewModel(
      name: 'Anjelina Joli',
      avatar: AppAssets.avatarAnjelina,
      avatarBackground: AppColors.avatarLilac,
      date: '30 Dec, 2020',
      rating: 5,
      text: 'Easy to order and the app shows exactly where the order is. Great service, thank you!',
    ),
  ];

  static const RatingSummary summary = RatingSummary(average: 4.5, total: 320, counts: [200, 150, 90, 30, 20]);
}
