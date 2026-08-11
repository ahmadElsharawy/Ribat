import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/location_service.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../prayer_times/data/datasources/prayer_times_local_datasource.dart';
import '../bloc/location_permission_cubit.dart';
import '../bloc/location_permission_state.dart';

/// **شاشة طلب صلاحية الموقع الإجبارية عند فتح تطبيق رِبَاط**
class LocationPermissionGateScreen extends StatelessWidget {
  const LocationPermissionGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locationService = LocationService();
    final localDataSource = PrayerTimesLocalDataSource();

    return BlocProvider(
      create: (context) => LocationPermissionCubit(
        locationService: locationService,
        localDataSource: localDataSource,
      )..checkPermissionOnStartup(),
      child: const _LocationPermissionGateView(),
    );
  }
}

class _LocationPermissionGateView extends StatelessWidget {
  const _LocationPermissionGateView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocListener<LocationPermissionCubit, LocationPermissionState>(
      listener: (context, state) {
        if (state is LocationPermissionGranted) {
          // فتح الشاشة الرئيسية فور الحصول على الصلاحية والإحداثيات
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const HomeScreen(),
            ),
          );
        }
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [AppColors.darkBackground, AppColors.primaryDark]
                  : [AppColors.lightBackground, AppColors.primary.withOpacity(0.1)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 20),
              child: BlocBuilder<LocationPermissionCubit, LocationPermissionState>(
                builder: (context, state) {
                  if (state is LocationPermissionChecking) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: AppColors.primary),
                          SizedBox(height: 16),
                          Text('جاري فحص وتحديث موقعك الجغرافي...'),
                        ],
                      ),
                    );
                  }

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Spacer(),

                      // --- أيقونة إسلامية فاخرة للموقع والقبلة ---
                      Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          size: 72,
                          color: AppColors.accentGold,
                        ),
                      ),

                      const SizedBox(height: 32),

                      Text(
                        'مرحباً بك في رِبَاط',
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontSize: 28,
                          color: isDark ? Colors.white : AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '«فَذَلِكُمُ الرِّبَاطُ»',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.accentGold,
                          fontStyle: FontStyle.italic,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // --- كارت التوضيح والإلزام بالصلاحية ---
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkCardBackground
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.accentGold.withOpacity(0.5),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.security_rounded,
                                  color: AppColors.accentGold,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'صلاحية الوصول للموقع مطلوبة',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'يعتمد تطبيق رِبَاط على موقعك الجغرافي لحساب مواقيت الصلاة الخمس بدقة فلكية وتحديد اتجاه القبلة 100% بدون اتصال بالإنترنت.\n\nلا يمكن فتح التطبيق بدون السماح بصلاحية الموقع.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.6,
                              ),
                              textAlign: TextAlign.start,
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      // --- الأزرار والتفاعل ---
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<LocationPermissionCubit>().requestPermission();
                        },
                        icon: const Icon(Icons.my_location_rounded),
                        label: const Text('السماح بالوصول للموقع'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      OutlinedButton.icon(
                        onPressed: () {
                          context.read<LocationPermissionCubit>().openSettings();
                        },
                        icon: const Icon(Icons.settings_rounded, color: AppColors.accentGold),
                        label: const Text('فتح إعدادات الجهاز'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.accentGold),
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
