import 'firebase_options.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';

import 'algae_assistant_service.dart';
import 'ai_scanner_service.dart';
import 'app_version_widget.dart';
import 'aquarium_management_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'local_reminder_service.dart';
import 'models/aquarium_reminder.dart';
import 'models/aquarium_model.dart' as models;
import 'models/aquarium_firestore_model.dart' show AquariumModel;
import 'models/water_standards.dart';
import 'models/water_parameter_config.dart';
import 'models/tank_care_schedule.dart';
import 'utils/water_assessment_localization.dart';
import 'utils/localized_labels.dart';
import 'utils/firebase_runtime.dart';
import 'utils/aquarium_model_conversion.dart';
import 'screens/aquarium_details_screen.dart';
import 'screens/auth_wrapper.dart';
import 'screens/calculators_screen.dart';
import 'screens/fertilizer_catalog_screen.dart';
import 'screens/fertilizing_today_screen.dart';
import 'screens/tank_fertilizer_schedule_screen.dart' show ScheduleTankRef;
import 'screens/help_center_screen.dart';
import 'screens/journal_and_reminders_screen.dart';
import 'screens/login_screen.dart';
import 'screens/module_visibility_screen.dart';
import 'screens/notification_settings_screen.dart';
import 'screens/partners_screen.dart';
import 'screens/reminders_screen.dart';
import 'screens/referral_screen.dart';
import 'screens/routine_templates_screen.dart';
import 'screens/water_change_simulator_screen.dart';
import 'screens/vacation_mode_screen.dart';
import 'screens/community_screen.dart';
import 'screens/species_atlas_screen.dart';
import 'screens/water_parameters_chart_screen.dart';
import 'services/auth_service.dart';
import 'services/admin_service.dart';
import 'services/firestore_service.dart';
import 'services/ai_diagnostic_case_service.dart';
import 'services/database_service.dart';
import 'services/firestore_sync_status.dart';
import 'services/experience_mode_controller.dart';
import 'services/pro_access_service.dart';
import 'services/referral_service.dart';
import 'services/app_update_service.dart';
import 'services/review_prompt_service.dart';
import 'services/theme_controller.dart';
import 'services/locale_controller.dart';
import 'services/module_visibility_controller.dart';
import 'services/ticket_service.dart';
import 'services/user_activity_service.dart';
import 'services/tank_care_schedule_service.dart';
import 'theme/app_theme.dart';
import 'water_test_screen.dart';
import 'widgets/pro_paywall_dialog.dart';
import 'widgets/firestore_reminders_widget.dart';
import 'widgets/dashboard_water_change_tile.dart';
import 'widgets/care_reminder_host.dart';

import 'package:akwarium/utils/app_snackbar.dart';

Future<void> main() async {
  debugPrint('[STARTUP] Dart entry reached before binding initialization.');
  WidgetsFlutterBinding.ensureInitialized();
  configureFlutterErrorRendering();
  debugPrint('[STARTUP] Widgets binding initialized.');
  _configureImagePicker();

  final bootstrap = _Bootstrap.bootstrap();
  debugPrint('[STARTUP] Scheduling first Flutter frame.');
  runApp(_RestartableApp(bootstrap: bootstrap));
  debugPrint(
    '[STARTUP] runApp() returned; initial Flutter widget is attached.',
  );

  unawaited(
    bootstrap
        .then((_) async {
          await LocalReminderService.instance.initialize();
          await LocalReminderService.instance.reconcile();
        })
        .timeout(const Duration(seconds: 12))
        .catchError((Object error, StackTrace stackTrace) {
          debugPrint('Background reminder initialization failed: $error');
          debugPrintStack(stackTrace: stackTrace);
        }),
  );
}

final _appRestartRevision = ValueNotifier<int>(0);

@visibleForTesting
void configureFlutterErrorRendering() {
  FlutterError.onError = (details) {
    debugPrint(
      '[UI FATAL] ${details.exceptionAsString()}\n'
      '${details.stack ?? StackTrace.empty}',
    );
    FlutterError.dumpErrorToConsole(details);
  };
  ErrorWidget.builder = (details) {
    final stack = details.stack?.toString() ?? 'Brak stack trace.';
    debugPrint(
      '[UI ERROR] ${details.exceptionAsString()}\n'
      'library=${details.library ?? 'unknown'}\n'
      'context=${details.context}\n'
      '$stack',
    );
    return const DarkAppErrorView();
  };
}

class _RestartableApp extends StatelessWidget {
  const _RestartableApp({required this.bootstrap});

  final Future<_Bootstrap> bootstrap;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _appRestartRevision,
      builder: (context, revision, _) => KeyedSubtree(
        key: ValueKey(revision),
        child: _StartupGate(bootstrap: bootstrap),
      ),
    );
  }
}

class DarkAppErrorView extends StatelessWidget {
  const DarkAppErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Theme(
        data: AppTheme.dark,
        child: Material(
          color: const Color(0xFF04131C),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Color(0xFF22D3EE),
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Nie udało się wyświetlić widoku',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Dane aplikacji nie zostały usunięte. Spróbuj odświeżyć widok.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFCBD5E1)),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => _appRestartRevision.value++,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Spróbuj ponownie'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StartupGate extends StatelessWidget {
  const _StartupGate({required this.bootstrap});

  final Future<_Bootstrap> bootstrap;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_Bootstrap>(
      future: bootstrap,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final result = snapshot.data!;
          debugPrint(
            '[STARTUP] Bootstrap complete; firebaseReady='
            '${result.firebaseReady}. Rendering app.',
          );
          return AkwarystaProApp(
            firebaseReady: result.firebaseReady,
            proPreferences: result.preferences,
          );
        }
        if (snapshot.hasError) {
          debugPrint(
            '[STARTUP] Bootstrap produced an unexpected error; '
            'rendering fallback app: ${snapshot.error}',
          );
          return const AkwarystaProApp(firebaseReady: false);
        }
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          darkTheme: AppTheme.dark,
          home: const Scaffold(
            backgroundColor: Color(0xFF04131C),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF14B8A6)),
            ),
          ),
        );
      },
    );
  }
}

void _configureImagePicker() {
  try {
    final implementation = ImagePickerPlatform.instance;
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        implementation is ImagePickerAndroid) {
      implementation.useAndroidPhotoPicker = true;
    }
  } on Object catch (error, stackTrace) {
    debugPrint('Image picker startup configuration failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}

class _Bootstrap {
  const _Bootstrap({required this.firebaseReady, required this.preferences});

  final bool firebaseReady;
  final SharedPreferences? preferences;

  static const _serviceTimeout = Duration(seconds: 4);

  static Future<_Bootstrap> bootstrap() async {
    final firebaseResult = _initializeFirebase();
    final preferencesResult = _loadPreferences();
    final formattingResult = _initializeDateFormatting();
    final results = await Future.wait([
      firebaseResult,
      preferencesResult,
      formattingResult,
    ]);

    return _Bootstrap(
      firebaseReady: results[0] as bool,
      preferences: results[1] as SharedPreferences?,
    );
  }

  static Future<bool> _initializeFirebase() async {
    try {
      final initialization =
          Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          ).then((_) {
            FirebaseFirestore.instance.settings = const Settings(
              persistenceEnabled: true,
            );
            UserActivityService.instance.initialize();
          });
      await initialization.timeout(_serviceTimeout);
      return true;
    } on TimeoutException {
      debugPrint('Firebase initialization timed out; rendering fallback UI.');
      return false;
    } on Object catch (error, stackTrace) {
      debugPrint('Firebase initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  static Future<SharedPreferences?> _loadPreferences() async {
    try {
      return await SharedPreferences.getInstance().timeout(_serviceTimeout);
    } on TimeoutException {
      debugPrint('SharedPreferences initialization timed out.');
      return null;
    } on Object catch (error, stackTrace) {
      debugPrint('SharedPreferences initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return null;
    }
  }

  static Future<void> _initializeDateFormatting() async {
    try {
      await Future.wait([
        initializeDateFormatting('en_US', null),
        initializeDateFormatting('pl_PL', null),
      ]).timeout(_serviceTimeout);
    } on TimeoutException {
      debugPrint('Date formatting initialization timed out.');
    } on Object catch (error, stackTrace) {
      debugPrint('Date formatting initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}

// ===========================
// MODELE DANYCH
// ===========================

class WaterTest {
  const WaterTest({
    required this.id,
    required this.timestamp,
    required this.ph,
    required this.no3,
    required this.po4,
    required this.fe,
    required this.kh,
    required this.gh,
    required this.temp,
  });

  final String id;
  final DateTime timestamp;
  final double ph;
  final double no3;
  final double po4;
  final double fe;
  final double kh;
  final double gh;
  final double temp;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'ph': ph,
      'no3': no3,
      'po4': po4,
      'fe': fe,
      'kh': kh,
      'gh': gh,
      'temp': temp,
    };
  }

  factory WaterTest.fromMap(Map<String, dynamic> map) {
    return WaterTest(
      id: map['id'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      ph: (map['ph'] as num).toDouble(),
      no3: (map['no3'] as num).toDouble(),
      po4: (map['po4'] as num).toDouble(),
      fe: (map['fe'] as num).toDouble(),
      kh: (map['kh'] as num).toDouble(),
      gh: (map['gh'] as num).toDouble(),
      temp: (map['temp'] as num).toDouble(),
    );
  }
}

class WaterChange {
  const WaterChange({
    required this.id,
    required this.timestamp,
    required this.volumeLiters,
    required this.notes,
  });

  final String id;
  final DateTime timestamp;
  final double volumeLiters;
  final String notes;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'volumeLiters': volumeLiters,
      'notes': notes,
    };
  }

  factory WaterChange.fromMap(Map<String, dynamic> map) {
    return WaterChange(
      id: map['id'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      volumeLiters: (map['volumeLiters'] as num).toDouble(),
      notes: map['notes'] as String? ?? '',
    );
  }
}

// ===========================
// APLIKACJA
// ===========================

class AkwarystaProApp extends StatelessWidget {
  const AkwarystaProApp({
    this.firebaseReady = false,
    this.proPreferences,
    super.key,
  });

  final bool firebaseReady;
  final SharedPreferences? proPreferences;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProAccessService>(
      create: (_) => ProAccessService(preferences: proPreferences)..init(),
      child: ChangeNotifierProvider<ThemeController>(
        create: (_) => ThemeController(preferences: proPreferences)..init(),
        child: ChangeNotifierProvider<LocaleController>(
          create: (_) => LocaleController(preferences: proPreferences)..init(),
          child: ChangeNotifierProvider<ExperienceModeController>(
            create: (_) =>
                ExperienceModeController(preferences: proPreferences)..init(),
            child: ChangeNotifierProvider<ModuleVisibilityController>(
              create: (_) =>
                  ModuleVisibilityController(preferences: proPreferences)
                    ..init(),
              child: firebaseReady
                  ? ChangeNotifierProvider<ReferralService>(
                      create: (_) => ReferralService()..init(),
                      child: ChangeNotifierProvider<TicketService>(
                        create: (_) => TicketService(),
                        child: ChangeNotifierProvider<models.AquariumProvider>(
                          create: (_) =>
                              models.AquariumProvider()..initialize(),
                          child: Builder(
                            builder: (context) =>
                                _buildApp(context, firebaseReady),
                          ),
                        ),
                      ),
                    )
                  : ChangeNotifierProvider<models.AquariumProvider>(
                      create: (_) => models.AquariumProvider()..initialize(),
                      child: Builder(
                        builder: (context) => _buildApp(context, firebaseReady),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildApp(BuildContext context, bool firebaseReady) {
    return MaterialApp(
      title: 'Akwarysta PRO',
      debugShowCheckedModeBanner: false,
      locale: context.watch<LocaleController>().locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      themeMode: context.watch<ThemeController>().themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: firebaseReady
          ? const AuthWrapper(authenticatedScreen: MainShell())
          : const LoginScreen(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/dashboard': (_) => const MainShell(),
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(ReviewPromptService.instance.initialize());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(AppUpdateService.instance.checkAndPrompt(context));
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(LocalReminderService.instance.reconcile());
      unawaited(AppUpdateService.instance.handleAppResumed(context));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = switch (_currentIndex) {
      0 => const DashboardPage(),
      1 => const JournalAndRemindersScreen(),
      2 => const ToolsPage(),
      _ => const ProfilePage(),
    };

    return Theme(
      data: AppTheme.dark,
      child: CareReminderHost(
        child: Scaffold(
          backgroundColor: const Color(0xFF04131C),
          body: DecoratedBox(
            decoration: const BoxDecoration(color: Color(0xFF04131C)),
            child: Material(
              color: Colors.transparent,
              child: SizedBox.expand(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: KeyedSubtree(
                    key: ValueKey(_currentIndex),
                    child: page,
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: _MainBottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
          ),
        ),
      ),
    );
  }
}

class _MainBottomNavigationBar extends StatelessWidget {
  const _MainBottomNavigationBar({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final destinations = [
      (
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard,
        label: l10n.navDashboard,
      ),
      (
        icon: Icons.menu_book_outlined,
        selectedIcon: Icons.menu_book,
        label: l10n.navJournal,
      ),
      (
        icon: Icons.build_outlined,
        selectedIcon: Icons.build,
        label: l10n.navTools,
      ),
      (
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        label: l10n.navProfile,
      ),
    ];
    final background =
        Theme.of(context).bottomNavigationBarTheme.backgroundColor ??
        const Color(0xFF1E293B);

    return DecoratedBox(
      key: const Key('mainBottomNavigation'),
      decoration: BoxDecoration(
        color: background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (final (index, destination) in destinations.indexed)
                Expanded(
                  child: _MainBottomNavigationItem(
                    key: Key('mainBottomNavigationItem_$index'),
                    icon: destination.icon,
                    selectedIcon: destination.selectedIcon,
                    label: destination.label,
                    selected: index == currentIndex,
                    onTap: () => onTap(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MainBottomNavigationItem extends StatelessWidget {
  const _MainBottomNavigationItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppTheme.dark.colorScheme.primary
        : AppTheme.dark.colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(selected ? selectedIcon : icon, color: color, size: 24),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 18,
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        key: ValueKey('navigationLabel:$label'),
                        maxLines: 1,
                        softWrap: false,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===========================
// PULPIT
// ===========================

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<models.AquariumProvider>();
    final experienceMode = context.watch<ExperienceModeController>();
    final showWaterTests = context
        .watch<ModuleVisibilityController>()
        .isVisible(AppModule.waterTests);
    final showSpeciesAtlas = context
        .watch<ModuleVisibilityController>()
        .isVisible(AppModule.speciesAtlas);
    final isBeginner = experienceMode.isBeginner;
    final showBeginnerGuide =
        experienceMode.isInitialized &&
        isBeginner &&
        !experienceMode.beginnerGuideCompleted;
    final activeAquarium = provider.selectedAquarium;
    if (activeAquarium == null || activeAquarium.id.trim().isEmpty) {
      return _PageContainer(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _DashboardHeader(),
              const SizedBox(height: 18),
              if (showBeginnerGuide) ...[
                _DashboardSetupGuide(
                  child: _BeginnerGuideCard(
                    aquariumExists: false,
                    showWaterTests: showWaterTests,
                    showSpeciesAtlas: showSpeciesAtlas,
                    onDimensions: () => showCreateAquariumDialog(context),
                    onWater: () =>
                        _showMessage(context, l10n.addAquariumToStart),
                    onLighting: () =>
                        _showMessage(context, l10n.addAquariumToStart),
                    onPlants: () =>
                        _showMessage(context, l10n.addAquariumToStart),
                  ),
                ),
                const SizedBox(height: 18),
              ],
              _DashboardEmptyAquariumCard(
                onAdd: () => showCreateAquariumDialog(context),
              ),
            ],
          ),
        ),
      );
    }
    final isArchived = activeAquarium.isArchived;
    final latestTest = provider.waterTests.isEmpty
        ? null
        : provider.waterTests.first;
    final trackedParameters = activeAquarium.waterParameterConfig?.enabled;
    final waterTestsEnabled =
        trackedParameters == null || trackedParameters.isNotEmpty;
    final latestChange = provider.waterChanges.isEmpty
        ? null
        : provider.waterChanges.first;
    final needsBasicSetup =
        activeAquarium.lengthCm == null ||
        activeAquarium.widthCm == null ||
        activeAquarium.heightCm == null ||
        (showWaterTests && waterTestsEnabled && latestTest == null);
    return _PageContainer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _DashboardHeader(),
            const SizedBox(height: 16),
            _DashboardConditionCard(
              aquarium: activeAquarium,
              latestTest: latestTest,
              latestChange: latestChange,
              showWaterTests: showWaterTests && waterTestsEnabled,
              onAddTest: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => const WaterTestScreen()),
              ),
              onWaterChange: () => _showWaterChangeDialog(context),
              onWaterAlerts: () {
                final alerts = latestWaterAlerts(
                  latestTest,
                  enabled: trackedParameters,
                );
                if (latestTest != null && alerts.isNotEmpty) {
                  _showWaterAlertsSheet(context, latestTest, alerts);
                }
              },
              onOpenAquarium: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => const AquariumManagementScreen(),
                ),
              ),
            ),
            if (!isArchived) ...[
              const SizedBox(height: 18),
              _DashboardQuickActions(
                showWaterTests: showWaterTests && waterTestsEnabled,
                showAiScanner: context
                    .watch<ModuleVisibilityController>()
                    .isVisible(AppModule.aiScanner),
                onTest: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(builder: (_) => const WaterTestScreen()),
                ),
                onTrends: () => _openWaterParameterCharts(
                  context,
                  aquarium: activeAquarium,
                ),
                onWaterChange: () => _showWaterChangeDialog(context),
                onFertilizing: () => showPreparationsQuickAction(context),
                onAiScanner: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(builder: (_) => const AiScannerPage()),
                ),
              ),
              const SizedBox(height: 18),
              FirestoreRemindersWidget(
                compact: true,
                allowEditing: false,
                onViewAll: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(builder: (_) => const RemindersScreen()),
                ),
              ),
            ],
            if (showBeginnerGuide && !isArchived && needsBasicSetup) ...[
              const SizedBox(height: 16),
              _DashboardSetupGuide(
                child: _BeginnerGuideCard(
                  aquariumExists: true,
                  showWaterTests: showWaterTests && waterTestsEnabled,
                  showSpeciesAtlas: showSpeciesAtlas,
                  onDimensions: () => showDialog<void>(
                    context: context,
                    builder: (_) => AddAquariumModal(initial: activeAquarium),
                  ),
                  onWater: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(builder: (_) => const WaterTestScreen()),
                  ),
                  onLighting: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AquariumManagementScreen(),
                    ),
                  ),
                  onPlants: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SpeciesAtlasScreen(
                        tankId: activeAquarium.id,
                        onCreateAquarium: () =>
                            showCreateAquariumDialog(context),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showWaterChangeDialog(BuildContext context) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const WaterChangeSimulatorScreen()),
    );
  }

  void _showMessage(BuildContext context, String message) {
    context.showAppSnackBar(SnackBar(content: Text(message)));
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    return StreamBuilder<User?>(
      stream: safeFirebaseUserChanges('DashboardHeader'),
      initialData: safeFirebaseCurrentUser('DashboardHeader'),
      builder: (context, snapshot) {
        final user =
            snapshot.data ?? safeFirebaseCurrentUser('DashboardHeader');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _dashboardGreeting(user, languageCode),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.yourDashboard,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: l10n.notifications,
                  onPressed: context.read<ProAccessService>().isProUser
                      ? () => Navigator.push<void>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RemindersScreen(),
                          ),
                        )
                      : () => context.showAppSnackBar(
                          SnackBar(content: Text(l10n.noNewNotifications)),
                        ),
                  icon: const Icon(Icons.notifications_none),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const TankSwitcher(),
          ],
        );
      },
    );
  }
}

class _DashboardEmptyAquariumCard extends StatelessWidget {
  const _DashboardEmptyAquariumCard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFF14B8A6).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Icon(
                Icons.water_drop_outlined,
                color: Color(0xFF22D3EE),
                size: 30,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.dashboardNoAquarium,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFCBD5E1)),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(l10n.addNewAquarium),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardConditionCard extends StatelessWidget {
  const _DashboardConditionCard({
    required this.aquarium,
    required this.latestTest,
    required this.latestChange,
    required this.showWaterTests,
    required this.onAddTest,
    required this.onWaterChange,
    required this.onWaterAlerts,
    required this.onOpenAquarium,
  });

  final models.AquariumProfile aquarium;
  final models.WaterTest? latestTest;
  final models.WaterChange? latestChange;
  final bool showWaterTests;
  final VoidCallback onAddTest;
  final VoidCallback onWaterChange;
  final VoidCallback onWaterAlerts;
  final VoidCallback onOpenAquarium;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: TankCareScheduleStore.instance,
    builder: (context, _) => _buildContent(
      context,
      TankCareScheduleStore.instance.peek(aquarium.id),
    ),
  );

  Widget _buildContent(BuildContext context, TankCareSchedule care) {
    final l10n = AppLocalizations.of(context)!;
    final enabled = aquarium.waterParameterConfig?.enabled;
    final alerts = showWaterTests
        ? latestWaterAlerts(latestTest, enabled: enabled)
        : const <WaterAssessment>[];
    final daysSinceChange = latestChange == null
        ? null
        : DateTime.now().difference(latestChange!.date).inDays;
    final scheduleDisabled = care.isConfigured && !care.waterChangeEnabled;
    final priority = aquarium.isArchived
        ? (
            icon: Icons.inventory_2_outlined,
            color: const Color(0xFF94A3B8),
            title: l10n.archivedHistoryNotice,
            message: l10n.openAquariumDetailsAction,
            action: l10n.openManagement,
            onTap: onOpenAquarium,
          )
        : showWaterTests && latestTest == null
        ? (
            icon: Icons.biotech_outlined,
            color: const Color(0xFF22D3EE),
            title: l10n.dashboardPriorityNoTest,
            message: l10n.dashboardPriorityNoTestDescription,
            action: l10n.addFirstTest,
            onTap: onAddTest,
          )
        : alerts.isNotEmpty
        ? (
            icon: Icons.warning_amber_rounded,
            color: Colors.orange.shade700,
            title: waterAssessmentLabel(l10n, alerts.first),
            message: waterAssessmentMessage(l10n, alerts.first),
            action: l10n.dashboardReviewAction,
            onTap: onWaterAlerts,
          )
        : !scheduleDisabled &&
              (daysSinceChange == null || daysSinceChange >= care.intervalDays)
        ? (
            icon: Icons.water_drop,
            color: const Color(0xFF14B8A6),
            title: l10n.waterChange,
            message: l10n.scheduleNextChange,
            action: l10n.addWaterChange,
            onTap: onWaterChange,
          )
        : (
            icon: Icons.verified_outlined,
            color: const Color(0xFF14B8A6),
            title: l10n.dashboardAllGood,
            message: l10n.dashboardAllGoodDescription,
            action: l10n.openManagement,
            onTap: onOpenAquarium,
          );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1F2C),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFF112938),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.water,
                  color: Color(0xFF22D3EE),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      aquarium.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${l10n.netVolumeShort(aquarium.volumeNetLiters.round())} · '
                      '${tankTypeLabel(l10n, aquarium.type)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.openManagement,
                onPressed: onOpenAquarium,
                icon: const Icon(Icons.chevron_right, color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF112938),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: priority.color.withValues(alpha: 0.24)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(priority.icon, color: priority.color, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        priority.title,
                        style: TextStyle(
                          color: priority.color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        priority.message,
                        style: const TextStyle(
                          color: Color(0xFFCBD5E1),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          DashboardWaterChangeTile(
            daysSinceChange: daysSinceChange,
            intervalDays: care.intervalDays,
            scheduleDisabled: scheduleDisabled,
            onTap: aquarium.isArchived ? null : onWaterChange,
          ),
          if (latestTest != null && showWaterTests) ...[
            DashboardParameterStrip(test: latestTest!, enabled: enabled),
            const SizedBox(height: 12),
          ],
          FilledButton.icon(
            onPressed: priority.onTap,
            icon: const Icon(Icons.bolt_outlined, size: 19),
            label: Text(priority.action),
          ),
        ],
      ),
    );
  }
}

@visibleForTesting
class DashboardParameterStrip extends StatelessWidget {
  const DashboardParameterStrip({required this.test, this.enabled, super.key});

  final models.WaterTest test;
  final Set<TrackedWaterParameter>? enabled;

  @override
  Widget build(BuildContext context) {
    final values =
        <(String, double?, String)>[
              ('pH', test.ph, ''),
              ('NO3', test.no3, 'mg/l'),
              ('NO2', test.no2, 'mg/l'),
              ('KH', test.kh, 'dKH'),
              ('GH', test.gh, 'dGH'),
              ('Chlor', test.chlorine, 'mg/l'),
              ('°C', test.temp, ''),
            ]
            .where((item) {
              if (item.$2 == null) return false;
              if (enabled == null) return true;
              final parameter = switch (item.$1) {
                'pH' => TrackedWaterParameter.ph,
                'NO3' => TrackedWaterParameter.no3,
                'NO2' => TrackedWaterParameter.no2,
                'KH' => TrackedWaterParameter.kh,
                'GH' => TrackedWaterParameter.gh,
                'Chlor' => TrackedWaterParameter.chlorine,
                '°C' => TrackedWaterParameter.temperature,
                _ => null,
              };
              return parameter != null && enabled!.contains(parameter);
            })
            .toList(growable: false);
    if (values.isEmpty) return const SizedBox.shrink();
    return Container(
      key: const Key('dashboardRecentParametersFrame'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF112938),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.biotech_outlined,
                size: 18,
                color: Color(0xFF22D3EE),
              ),
              const SizedBox(width: 7),
              Text(
                AppLocalizations.of(context)!.recentParameters,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final value in values)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B1F2C),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    '${value.$1} '
                    '${value.$2!.toStringAsFixed(value.$2! < 10 ? 1 : 0)}'
                    '${value.$3.isEmpty ? '' : ' ${value.$3}'}',
                    style: const TextStyle(
                      color: Color(0xFFE2E8F0),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

void _openWaterParameterCharts(
  BuildContext context, {
  models.AquariumProfile? aquarium,
}) {
  final selected =
      aquarium ?? context.read<models.AquariumProvider>().selectedAquarium;
  if (selected == null || selected.id.trim().isEmpty) {
    context.showAppSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.addAquariumToStart)),
    );
    return;
  }
  Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) => WaterParametersChartScreen(
        aquarium: aquariumModelFromProfile(selected),
      ),
    ),
  );
}

class _DashboardQuickActions extends StatelessWidget {
  const _DashboardQuickActions({
    required this.showWaterTests,
    required this.showAiScanner,
    required this.onTest,
    required this.onTrends,
    required this.onWaterChange,
    required this.onFertilizing,
    required this.onAiScanner,
  });

  final bool showWaterTests;
  final bool showAiScanner;
  final VoidCallback onTest;
  final VoidCallback onTrends;
  final VoidCallback onWaterChange;
  final VoidCallback onFertilizing;
  final VoidCallback onAiScanner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final actions = <(Widget, String, VoidCallback)>[
      if (showWaterTests)
        (
          const Icon(
            Icons.biotech_outlined,
            color: Color(0xFF22D3EE),
            size: 24,
          ),
          l10n.dashboardQuickMeasure,
          onTest,
        ),
      if (showWaterTests)
        (
          const Icon(
            Icons.show_chart_outlined,
            color: Color(0xFF22D3EE),
            size: 24,
          ),
          l10n.chartTrendsShort,
          onTrends,
        ),
      (
        const _WaterChangeActionIcon(),
        l10n.dashboardQuickWaterChange,
        onWaterChange,
      ),
      (
        const Icon(Icons.science_outlined, color: Color(0xFF22D3EE), size: 24),
        l10n.quickPreparations,
        onFertilizing,
      ),
      if (showAiScanner)
        (
          const Icon(
            Icons.auto_awesome_outlined,
            color: Color(0xFF22D3EE),
            size: 24,
          ),
          l10n.dashboardQuickAi,
          onAiScanner,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(title: l10n.quickActions),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 520 ? 4 : 2;
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            final actionHeight =
                82.0 + (textScale > 1 ? (textScale - 1) * 30 : 0);
            return GridView.count(
              crossAxisCount: columns,
              mainAxisExtent: actionHeight,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final action in actions)
                  _DashboardQuickAction(
                    icon: action.$1,
                    label: action.$2,
                    onTap: action.$3,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _DashboardQuickAction extends StatelessWidget {
  const _DashboardQuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF0B1F2C),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WaterChangeActionIcon extends StatelessWidget {
  const _WaterChangeActionIcon();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 28,
    height: 26,
    child: Stack(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Icon(
            Icons.water_drop_outlined,
            color: Color(0xFF22D3EE),
            size: 22,
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Icon(Icons.sync, color: Color(0xFF14B8A6), size: 15),
        ),
      ],
    ),
  );
}

class _DashboardSetupGuide extends StatelessWidget {
  const _DashboardSetupGuide({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: const Icon(Icons.school_outlined, color: Color(0xFF14B8A6)),
        title: Text(
          l10n.dashboardSetupGuideTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          l10n.dashboardSetupGuideSubtitle,
          style: const TextStyle(fontSize: 12),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        children: [child],
      ),
    );
  }
}

class _BeginnerGuideCard extends StatefulWidget {
  const _BeginnerGuideCard({
    required this.aquariumExists,
    this.showWaterTests = true,
    this.showSpeciesAtlas = true,
    required this.onDimensions,
    required this.onWater,
    required this.onLighting,
    required this.onPlants,
  });

  final bool aquariumExists;
  final bool showWaterTests;
  final bool showSpeciesAtlas;
  final VoidCallback onDimensions;
  final VoidCallback onWater;
  final VoidCallback onLighting;
  final VoidCallback onPlants;

  @override
  State<_BeginnerGuideCard> createState() => _BeginnerGuideCardState();
}

class _BeginnerGuideCardState extends State<_BeginnerGuideCard> {
  int _stepIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final steps = [
      (
        l10n.beginnerStepDimensions,
        l10n.beginnerStepDimensionsDescription,
        widget.aquariumExists
            ? l10n.beginnerDimensionsAction
            : l10n.addNewAquarium,
        Icons.straighten,
        widget.onDimensions,
      ),
      if (widget.showWaterTests)
        (
          l10n.beginnerStepWater,
          l10n.beginnerStepWaterDescription,
          l10n.enterWaterTest,
          Icons.water_drop_outlined,
          widget.onWater,
        ),
      (
        l10n.beginnerStepLighting,
        l10n.beginnerStepLightingDescription,
        l10n.beginnerLightingAction,
        Icons.light_mode_outlined,
        widget.onLighting,
      ),
      if (widget.showSpeciesAtlas)
        (
          l10n.beginnerStepPlants,
          l10n.beginnerStepPlantsDescription,
          l10n.speciesAtlasTitle,
          Icons.eco_outlined,
          widget.onPlants,
        ),
    ];
    final stepIndex = _stepIndex.clamp(0, steps.length - 1).toInt();
    final step = steps[stepIndex];
    final isLastStep = stepIndex == steps.length - 1;
    final canAdvance = widget.aquariumExists && !isLastStep;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.school_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.beginnerGuideTitle,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(l10n.beginnerGuideIntro),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: (stepIndex + 1) / steps.length,
                  ),
                ),
                const SizedBox(width: 12),
                Text('${stepIndex + 1} / ${steps.length}'),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              step.$1,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(step.$2),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: !widget.aquariumExists && stepIndex > 0
                    ? null
                    : () async {
                        if (isLastStep) await _completeGuide();
                        step.$5();
                      },
                icon: Icon(step.$4),
                label: Text(step.$3),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                TextButton.icon(
                  onPressed: stepIndex == 0
                      ? null
                      : () => setState(() => _stepIndex = stepIndex - 1),
                  icon: const Icon(Icons.chevron_left),
                  label: Text(l10n.beginnerPreviousStep),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: canAdvance
                      ? () => setState(() => _stepIndex = stepIndex + 1)
                      : isLastStep && widget.aquariumExists
                      ? _completeGuide
                      : null,
                  icon: Icon(isLastStep ? Icons.check : Icons.chevron_right),
                  label: Text(
                    isLastStep
                        ? l10n.beginnerFinishGuide
                        : l10n.beginnerNextStep,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _completeGuide() async {
    try {
      await context.read<ExperienceModeController>().completeBeginnerGuide();
    } on Object catch (error, stackTrace) {
      debugPrint('Beginner guide completion could not be saved: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) {
        context.showAppSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.beginnerGuideSaveFailed,
            ),
          ),
        );
      }
    }
  }
}

// ===========================
// NARZĘDZIA
// ===========================

class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBeginner = context.watch<ExperienceModeController>().isBeginner;
    final visibility = context.watch<ModuleVisibilityController>();
    return _PageContainer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              eyebrow: l10n.toolsCenter,
              title: l10n.tools,
              subtitle: l10n.toolsSubtitle,
            ),
            if (visibility.isVisible(AppModule.community)) ...[
              _ToolCard(
                icon: Icons.forum_outlined,
                color: Colors.cyan.shade700,
                title: l10n.communityTitle,
                description: l10n.communityDescription,
                buttonLabel: l10n.communityOpen,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CommunityScreen()),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (visibility.isVisible(AppModule.partners)) ...[
              _ToolCard(
                icon: Icons.handshake_outlined,
                color: Colors.amber.shade700,
                title: l10n.partnersTitle,
                description: l10n.partnersDescription,
                buttonLabel: l10n.partnersOpen,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PartnersScreen()),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (visibility.isVisible(AppModule.templates)) ...[
              _ToolCard(
                icon: Icons.auto_stories_outlined,
                color: Colors.teal,
                title: l10n.templatesTitle,
                description: l10n.templatesSubtitle,
                buttonLabel: l10n.templatesOpen,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RoutineTemplatesScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
            _ToolCard(
              icon: Icons.water_drop_outlined,
              color: Colors.cyan,
              title: l10n.tanksAndStock,
              description: l10n.tanksAndStockDescription,
              buttonLabel: l10n.openManagement,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AquariumManagementScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _ToolCard(
              icon: Icons.sync_alt_outlined,
              color: const Color(0xFF14B8A6),
              title: l10n.waterChangeSimulatorTitle,
              description: l10n.waterChangeSimulatorDescription,
              buttonLabel: l10n.openCalculator,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const WaterChangeSimulatorScreen(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _ToolCard(
              icon: Icons.luggage_outlined,
              color: Colors.amber.shade700,
              title: l10n.vacationModeTitle,
              description: l10n.vacationModeDescription,
              buttonLabel: l10n.vacationOpenMode,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const VacationModeScreen()),
              ),
            ),
            if (visibility.isVisible(AppModule.waterTests)) ...[
              const SizedBox(height: 12),
              _ToolCard(
                icon: Icons.science_outlined,
                color: Colors.teal,
                title: l10n.waterTests,
                description: l10n.waterTestsDescription,
                buttonLabel: l10n.openTests,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WaterTestScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              _ToolCard(
                icon: Icons.show_chart_outlined,
                color: Colors.cyan,
                title: l10n.chartTrendsShort,
                description: l10n.chartTrendsDescription,
                buttonLabel: l10n.chartTrendsShort,
                onTap: () => _openWaterParameterCharts(context),
              ),
            ],
            if (visibility.isVisible(AppModule.speciesAtlas)) ...[
              const SizedBox(height: 12),
              _ToolCard(
                icon: Icons.menu_book_outlined,
                color: Colors.teal.shade700,
                title: l10n.knowledgeBaseTitle,
                description: l10n.knowledgeBaseDesc,
                buttonLabel: l10n.openAtlas,
                premium: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SpeciesAtlasScreen(
                        tankId: context
                            .read<models.AquariumProvider>()
                            .resolveAquariumId(),
                        onCreateAquarium: () =>
                            showCreateAquariumDialog(context),
                      ),
                    ),
                  );
                },
              ),
            ],
            if (visibility.isVisible(AppModule.calculators)) ...[
              const SizedBox(height: 12),
              _ToolCard(
                icon: Icons.inventory_2_outlined,
                color: Colors.teal,
                title: l10n.fertilizerCatalogTitle,
                description: l10n.fertilizerCatalogDescription,
                buttonLabel: l10n.fertilizerCatalogOpen,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FertilizerCatalogScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _ToolCard(
                icon: Icons.event_repeat_outlined,
                color: const Color(0xFF10B981),
                title: l10n.fertScheduleAllTanksTitle,
                description: l10n.fertScheduleAllTanksDescription,
                buttonLabel: l10n.fertScheduleOpen,
                onTap: () {
                  final tanks = context
                      .read<models.AquariumProvider>()
                      .aquariums
                      .map((tank) => ScheduleTankRef(tank.id, tank.name))
                      .toList();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FertilizingTodayScreen(tanks: tanks),
                    ),
                  );
                },
              ),
            ],
            if (!isBeginner && visibility.isVisible(AppModule.calculators)) ...[
              const SizedBox(height: 12),
              _ToolCard(
                icon: Icons.calculate_outlined,
                color: Colors.indigo,
                title: l10n.fertilizerCalcTitle,
                description: l10n.fertilizerCalcDesc,
                buttonLabel: l10n.openCalculator,
                premium: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AquariumCalculatorsScreen(),
                    ),
                  );
                },
              ),
            ],
            if (visibility.isVisible(AppModule.aiScanner)) ...[
              const SizedBox(height: 12),
              _ToolCard(
                icon: Icons.auto_awesome,
                color: Colors.deepPurple,
                title: l10n.aiScannerTitle,
                description: l10n.aiScannerDesc,
                buttonLabel: l10n.startDiagnosis,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AiScannerPage()),
                  );
                },
              ),
            ],
            if (visibility.isVisible(AppModule.algaeAssistant)) ...[
              const SizedBox(height: 12),
              _ToolCard(
                icon: Icons.eco_outlined,
                color: Colors.green.shade700,
                title: l10n.algaeAssistantTitle,
                description: l10n.algaeAssistantDesc,
                buttonLabel: l10n.startDiagnosis,
                onTap: () => _showAlgaeDialog(context),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showAlgaeDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AlgaeAssistantPage()),
    );
  }
}

class _AlgaeTypeOption {
  const _AlgaeTypeOption(this.value, this.label, this.icon, this.color);

  final String value;
  final String label;
  final IconData icon;
  final Color color;
}

class AlgaeAssistantPage extends StatefulWidget {
  const AlgaeAssistantPage({super.key});

  @override
  State<AlgaeAssistantPage> createState() => _AlgaeAssistantPageState();
}

class _AlgaeAssistantPageState extends State<AlgaeAssistantPage> {
  static const _algaeValues = [
    'Krasnorosty / BBA',
    'Zielenice',
    'Sinice / cyjanobakterie',
    'Okrzemki',
    'Pył na szybie',
    'Nitkowate',
  ];

  final _service = AlgaeAssistantService();
  final _no3 = TextEditingController();
  final _po4 = TextEditingController();
  final _fe = TextEditingController();
  final _ph = TextEditingController();
  final _kh = TextEditingController();
  final _co2 = TextEditingController();
  final _lightHours = TextEditingController(text: '8');
  final _picker = ImagePicker();
  final _editedWaterFields = <String>{};
  String _selectedAlgae = _algaeValues.first;
  String _substrate = 'gravel';
  bool _hasCo2 = false;
  Uint8List? _imageBytes;
  String? _imageMimeType;
  AlgaeDiagnosticResult? _result;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<models.AquariumProvider>();
    final aquariumId = provider.resolveAquariumId();
    final latest = provider.waterTests.firstOrNull;
    _no3.text = _formatMeasurement(latest?.no3);
    _po4.text = _formatMeasurement(latest?.po4);
    _fe.text = _formatMeasurement(latest?.fe);
    _ph.text = _formatMeasurement(latest?.ph);
    _kh.text = _formatMeasurement(latest?.kh);
    _co2.text = _formatMeasurement(latest?.co2);
    unawaited(_prefillLatestFirestoreMeasurement(aquariumId));
  }

  Future<void> _prefillLatestFirestoreMeasurement(String aquariumId) async {
    if (aquariumId.trim().isEmpty) return;
    try {
      final measurements = await FirestoreService()
          .getWaterParameters(aquariumId)
          .first;
      if (!mounted || measurements.isEmpty) return;
      final latest = measurements.first;
      setState(() {
        if (!_editedWaterFields.contains('NO3')) {
          _no3.text = _formatMeasurement(latest.no3);
        }
        if (!_editedWaterFields.contains('PO4')) {
          _po4.text = _formatMeasurement(latest.po4);
        }
        if (!_editedWaterFields.contains('Fe')) {
          _fe.text = _formatMeasurement(latest.fe);
        }
        if (!_editedWaterFields.contains('pH')) {
          _ph.text = _formatMeasurement(latest.ph);
        }
        if (!_editedWaterFields.contains('KH')) {
          _kh.text = _formatMeasurement(latest.kh);
        }
        if (!_editedWaterFields.contains('CO2')) {
          _co2.text = _formatMeasurement(latest.co2);
        }
      });
    } on Object catch (error) {
      debugPrint('Nie udało się pobrać ostatnich parametrów wody: $error');
    }
  }

  @override
  void dispose() {
    for (final controller in [_no3, _po4, _fe, _ph, _kh, _co2, _lightHours]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final algaeTypes = [
      _AlgaeTypeOption(
        _algaeValues[0],
        l10n.algaeBba,
        Icons.grass,
        Colors.deepOrange,
      ),
      _AlgaeTypeOption(
        _algaeValues[1],
        l10n.algaeGreen,
        Icons.brightness_5,
        Colors.green,
      ),
      _AlgaeTypeOption(
        _algaeValues[2],
        l10n.algaeCyanobacteria,
        Icons.water,
        Colors.blue,
      ),
      _AlgaeTypeOption(
        _algaeValues[3],
        l10n.algaeDiatoms,
        Icons.blur_on,
        Colors.brown,
      ),
      _AlgaeTypeOption(
        _algaeValues[4],
        l10n.algaeDust,
        Icons.blur_circular,
        Colors.amber,
      ),
      _AlgaeTypeOption(
        _algaeValues[5],
        l10n.algaeThread,
        Icons.linear_scale,
        Colors.lightGreen,
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.algaeAssistantTitle)),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          32 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.algaeQuestion,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: algaeTypes.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 88,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                final option = algaeTypes[index];
                final selected = option.value == _selectedAlgae;
                return InkWell(
                  onTap: () => setState(() => _selectedAlgae = option.value),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: selected
                          ? option.color.withAlpha(25)
                          : theme.cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? option.color
                            : theme.colorScheme.outline,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(option.icon, color: option.color),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            option.label,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(
                _imageBytes == null
                    ? l10n.addAlgaePhotoOptional
                    : l10n.changeAlgaePhoto,
              ),
            ),
            if (_imageBytes != null) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  _imageBytes!,
                  height: 150,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              l10n.recentWaterParams,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.paramsLoadedInfo,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            _measurementFields(),
            const SizedBox(height: 18),
            Text(
              l10n.tankConditions,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _lightHours,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.lightHours,
                      suffixText: 'h',
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      filled: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _substrate,
                    dropdownColor: Theme.of(context).cardColor,
                    decoration: InputDecoration(
                      labelText: l10n.substrateType,
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      filled: true,
                    ),
                    items: const ['gravel', 'activeSoil', 'mineral', 'other']
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(switch (value) {
                              'activeSoil' => l10n.substrateActiveSoil,
                              'mineral' => l10n.substrateMineral,
                              'other' => l10n.substrateOther,
                              _ => l10n.gravelSand,
                            }),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _substrate = value!),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.co2Dosing),
              subtitle: Text(l10n.includeCo2InDiagnosis),
              value: _hasCo2,
              onChanged: (value) => setState(() => _hasCo2 = value),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _loading ? null : _diagnose,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(
                _loading ? l10n.analyzingConditions : l10n.diagnoseProblem,
              ),
            ),
            if (_loading)
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(width: 14),
                        Expanded(child: Text(l10n.analyzingAlgaeAndParameters)),
                      ],
                    ),
                  ),
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Colors.red.shade800),
                  ),
                ),
              ),
            ],
            if (_result case final result?) ...[
              const SizedBox(height: 18),
              _AlgaeResultCard(result: result, onSave: _saveToJournal),
            ],
          ],
        ),
      ),
    );
  }

  Widget _measurementFields() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _numberField(_no3, 'NO3', 'mg/l'),
        _numberField(_po4, 'PO4', 'mg/l'),
        _numberField(_co2, AppLocalizations.of(context)!.co2Label, 'mg/L'),
        _numberField(_fe, 'Fe', 'mg/l'),
        _numberField(_ph, 'pH', ''),
        _numberField(_kh, 'KH', '°dKH'),
      ],
    );
  }

  Widget _numberField(
    TextEditingController controller,
    String label,
    String suffix,
  ) {
    return SizedBox(
      width: 106,
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => _editedWaterFields.add(label),
        decoration: InputDecoration(labelText: label, suffixText: suffix),
      ),
    );
  }

  Future<void> _pickImage() async {
    final l10n = AppLocalizations.of(context)!;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(l10n.cameraAction),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.galleryAction),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final file = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _imageBytes = bytes;
      _imageMimeType = _mimeFor(file.name);
    });
  }

  Future<void> _diagnose() async {
    final input = AlgaeDiagnosticInput(
      algaeType: _selectedAlgae,
      no3: _number(_no3),
      po4: _number(_po4),
      fe: _number(_fe),
      ph: _number(_ph),
      kh: _number(_kh),
      lightHours: _number(_lightHours),
      co2: _hasCo2,
      co2MgPerLiter: _optionalNumber(_co2),
      substrate: _substrate,
      imageBytes: _imageBytes,
      imageMimeType: _imageMimeType,
    );
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final result = await _service.diagnose(input);
      if (mounted) {
        setState(() {
          _result = result;
          _loading = false;
        });
      }
    } on Exception catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.toString();
        });
      }
    }
  }

  void _saveToJournal(AlgaeDiagnosticResult result) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<models.AquariumProvider>();
    final aquariumId = provider.resolveAquariumId();
    if (aquariumId.isEmpty) {
      context.showAppSnackBar(SnackBar(content: Text(l10n.addAquariumToStart)));
      return;
    }

    provider.addJournalEntry(
      models.JournalEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        aquariumId: aquariumId,
        date: DateTime.now(),
        title: l10n.algaeDiagnosisTitle(result.algaeName),
        description:
            '${result.cause}\n\n${l10n.actionPlanTitle}:\n${result.actions.asMap().entries.map((entry) => '${entry.key + 1}. ${entry.value}').join('\n')}',
        type: 'algaeDiagnosis',
        category: models.JournalCategory.algae,
        tags: [l10n.knowledgeCategoryAlgae, l10n.smartDiagnosis],
        attachedWaterParameters: {
          'NO3': _number(_no3),
          'PO4': _number(_po4),
          'Fe': _number(_fe),
          'pH': _number(_ph),
          'KH': _number(_kh),
          ...?_co2WaterParameter(),
        },
        imagePaths: _imageBytes == null
            ? const []
            : ['data:${_imageMimeType ?? 'image/jpeg'};base64,${base64Encode(_imageBytes!)}'],
      ),
    );
    context.showAppSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.diagnosisSaved)),
    );
  }

  double _number(TextEditingController controller) =>
      double.tryParse(controller.text.trim().replaceAll(',', '.')) ?? 0;

  double? _optionalNumber(TextEditingController controller) {
    final text = controller.text.trim().replaceAll(',', '.');
    return text.isEmpty ? null : double.tryParse(text);
  }

  Map<String, double>? _co2WaterParameter() {
    final value = _optionalNumber(_co2);
    return value == null ? null : {'CO2': value};
  }

  String _formatMeasurement(double? value) => value == null
      ? ''
      : value.toStringAsFixed(2).replaceFirst(RegExp(r'\.00$'), '');

  String _mimeFor(String name) =>
      name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';
}

class _AlgaeResultCard extends StatelessWidget {
  const _AlgaeResultCard({required this.result, required this.onSave});

  final AlgaeDiagnosticResult result;
  final ValueChanged<AlgaeDiagnosticResult> onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (result.isMock)
              Chip(
                avatar: const Icon(Icons.science_outlined, size: 18),
                label: Text(l10n.mockAiUnavailable),
              ),
            Text(
              l10n.algaeDiagnosisTitle(result.algaeName),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(result.cause),
            const SizedBox(height: 18),
            Text(
              l10n.actionPlanTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...result.actions.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 12,
                      child: Text(
                        '${entry.key + 1}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(entry.value)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => onSave(result),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: Text(AppLocalizations.of(context)!.saveToJournal),
            ),
          ],
        ),
      ),
    );
  }
}

enum _AiScannerState { locked, idle, selectingImage, loading, success, error }

class AiScannerPage extends StatefulWidget {
  const AiScannerPage({super.key});

  @override
  State<AiScannerPage> createState() => _AiScannerPageState();
}

class _AiScannerPageState extends State<AiScannerPage> {
  final _picker = ImagePicker();
  final _service = AiScannerService();
  Uint8List? _imageBytes;
  String? _mimeType;
  AiDiagnosisResult? _result;
  AiDiagnosisException? _failure;
  _AiScannerState _state = _AiScannerState.idle;

  bool get _isBusy =>
      _state == _AiScannerState.selectingImage ||
      _state == _AiScannerState.loading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isPro = context.watch<ProAccessService>().isProUser;
    final state = isPro ? _state : _AiScannerState.locked;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aiScannerTitle)),
      body: SafeArea(
        minimum: const EdgeInsets.only(top: 8),
        child: _PageContainer(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: state == _AiScannerState.locked
                ? _buildLocked(context, l10n)
                : _buildScanner(context, l10n, state),
          ),
        ),
      ),
    );
  }

  Widget _buildLocked(BuildContext context, AppLocalizations l10n) {
    return Center(
      key: const ValueKey('locked'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 48),
                const SizedBox(height: 16),
                Text(
                  l10n.scannerLockedTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.scannerLockedDescription,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _openPaywall,
                  icon: const Icon(Icons.workspace_premium_outlined),
                  label: Text(l10n.scannerUnlockPro),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScanner(
    BuildContext context,
    AppLocalizations l10n,
    _AiScannerState state,
  ) {
    final theme = Theme.of(context);
    final isLoading = state == _AiScannerState.loading;
    final isSelecting = state == _AiScannerState.selectingImage;
    return SingleChildScrollView(
      key: const ValueKey('scanner'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _PremiumBanner(),
              const SizedBox(height: 12),
              Text(l10n.scannerIntro),
              const SizedBox(height: 16),
              Card(
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  height: 280,
                  child: _imageBytes == null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_a_photo_outlined,
                                  size: 52,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  l10n.scannerNoPhotoSelected,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                      : Image.memory(
                          _imageBytes!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) =>
                              Center(child: Text(l10n.scannerInvalidImage)),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _isBusy
                        ? null
                        : () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: Text(l10n.scannerTakePhoto),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isBusy
                        ? null
                        : () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l10n.scannerChoosePhoto),
                  ),
                ],
              ),
              if (_imageBytes != null) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _isBusy ? null : _analyze,
                  icon: isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(l10n.scannerAnalyzeAction),
                ),
              ],
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: isSelecting || isLoading
                    ? _ScannerLoadingCard(
                        key: ValueKey(state),
                        title: isSelecting
                            ? l10n.scannerSelectingPhoto
                            : l10n.scannerLoadingTitle,
                        description: l10n.scannerLoadingDescription,
                      )
                    : state == _AiScannerState.error && _failure != null
                    ? _ScannerErrorCard(
                        key: const ValueKey('error'),
                        message: _failureMessage(l10n, _failure!),
                        debugDetails: _failure!.debugDetails,
                        retryLabel: l10n.scannerTryAgain,
                        onRetry: _imageBytes == null
                            ? () => _pickImage(ImageSource.gallery)
                            : _analyze,
                      )
                    : state == _AiScannerState.success && _result != null
                    ? _DiagnosisResultCard(
                        key: const ValueKey('result'),
                        result: _result!,
                        imageBytes: _imageBytes!,
                        onSave: () => _saveDiagnosis(
                          result: _result!,
                          imageBytes: _imageBytes!,
                        ),
                      )
                    : const SizedBox.shrink(key: ValueKey('idle')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _ensurePro() async {
    if (context.read<ProAccessService>().isProUser) return true;
    if (!mounted) return false;

    setState(() => _state = _AiScannerState.locked);
    try {
      await ProPaywallDialog.show(
        context,
        headline: AppLocalizations.of(context)!.scannerLockedTitle,
      );
    } on Object catch (error, stackTrace) {
      debugPrint('AI scanner paywall failed to open: $error\n$stackTrace');
      if (mounted) {
        context.showAppSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.scannerUnexpectedFailure,
            ),
          ),
        );
      }
      return false;
    }
    if (!mounted) return false;
    final isPro = context.read<ProAccessService>().isProUser;
    setState(
      () => _state = isPro ? _AiScannerState.idle : _AiScannerState.locked,
    );
    return isPro;
  }

  Future<void> _openPaywall() async {
    await _ensurePro();
  }

  Future<void> _pickImage(ImageSource source) async {
    if (!await _ensurePro() || !mounted) return;
    final previousState = _result == null
        ? _AiScannerState.idle
        : _AiScannerState.success;
    setState(() {
      _state = _AiScannerState.selectingImage;
      _failure = null;
    });
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 88,
        maxWidth: 1800,
      );
      if (!mounted) return;
      if (file == null) {
        setState(() => _state = previousState);
        return;
      }
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty) {
        setState(() {
          _failure = const AiDiagnosisException(
            AiDiagnosisFailure.invalidImage,
          );
          _state = _AiScannerState.error;
        });
        return;
      }
      final detectedMimeType = AiScannerService.detectImageMimeType(bytes);
      if (detectedMimeType == null) {
        setState(() {
          _imageBytes = null;
          _mimeType = null;
          _failure = const AiDiagnosisException(
            AiDiagnosisFailure.unsupportedImage,
          );
          _state = _AiScannerState.error;
        });
        return;
      }
      setState(() {
        _imageBytes = bytes;
        _mimeType = detectedMimeType;
        _result = null;
        _failure = null;
        _state = _AiScannerState.idle;
      });
    } on PlatformException catch (error, stackTrace) {
      debugPrint('AI scanner image picker failed: $error\n$stackTrace');
      if (!mounted) return;
      final failure =
          source == ImageSource.camera &&
              (error.code.toLowerCase().contains('denied') ||
                  error.code.toLowerCase().contains('permission'))
          ? AiDiagnosisFailure.cameraPermissionDenied
          : source == ImageSource.camera &&
                (error.code.toLowerCase().contains('camera') ||
                    error.code.toLowerCase().contains('available'))
          ? AiDiagnosisFailure.cameraUnavailable
          : AiDiagnosisFailure.imagePicker;
      setState(() {
        _failure = AiDiagnosisException(failure);
        _state = _AiScannerState.error;
      });
    } on Object catch (error, stackTrace) {
      debugPrint('AI scanner image read failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _failure = const AiDiagnosisException(AiDiagnosisFailure.imagePicker);
        _state = _AiScannerState.error;
      });
    }
  }

  Future<void> _analyze() async {
    if (!await _ensurePro() || !mounted) return;
    final image = _imageBytes;
    if (image == null || image.isEmpty) {
      setState(() {
        _failure = const AiDiagnosisException(AiDiagnosisFailure.invalidImage);
        _state = _AiScannerState.error;
      });
      return;
    }

    setState(() {
      _state = _AiScannerState.loading;
      _failure = null;
      _result = null;
    });
    try {
      final diagnosis = await _service.diagnose(
        imageBytes: image,
        mimeType: _mimeType ?? 'image/jpeg',
        languageCode: Localizations.localeOf(context).languageCode,
      );
      if (!mounted) return;
      setState(() {
        _result = diagnosis;
        _state = _AiScannerState.success;
      });
    } on AiDiagnosisException catch (error) {
      if (kDebugMode && error.debugDetails != null) {
        debugPrint('AI scanner diagnostic: ${error.debugDetails}');
      }
      if (error.failure == AiDiagnosisFailure.unavailable ||
          error.failure == AiDiagnosisFailure.requestFailed ||
          error.failure == AiDiagnosisFailure.network ||
          error.failure == AiDiagnosisFailure.backendConfiguration) {
        ReviewPromptService.instance.markCriticalFailure();
      }
      if (!mounted) return;
      setState(() {
        _failure = error;
        _state = _AiScannerState.error;
      });
    } on Object catch (error, stackTrace) {
      ReviewPromptService.instance.markCriticalFailure();
      debugPrint('AI diagnosis failed unexpectedly: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _failure = const AiDiagnosisException(AiDiagnosisFailure.unavailable);
        _state = _AiScannerState.error;
      });
    }
  }

  Future<void> _saveDiagnosis({
    required AiDiagnosisResult result,
    required Uint8List imageBytes,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final user = safeFirebaseCurrentUser('SaveAiDiagnosis');
    if (user == null) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.aiCaseLoginRequired)),
      );
      return;
    }
    final provider = context.read<models.AquariumProvider?>();
    final aquariums =
        provider?.aquariums
            .where((item) => !item.isArchived)
            .toList(growable: false) ??
        const <models.AquariumProfile>[];
    if (aquariums.isEmpty) {
      context.showAppSnackBar(SnackBar(content: Text(l10n.aiCaseNoAquarium)));
      return;
    }
    final options = await showDialog<_AiCaseSaveOptions>(
      context: context,
      builder: (_) => _AiCaseSaveDialog(
        aquariums: aquariums,
        activeAquariumId: provider?.activeAquariumId ?? '',
      ),
    );
    if (options == null || !mounted) return;

    final selectedAquarium = aquariums.firstWhere(
      (item) => item.id == options.aquariumId,
      orElse: () => aquariums.first,
    );
    final nextCheckAt = options.scheduleReminder
        ? DateTime.now().add(Duration(days: options.reminderDays))
        : null;
    setState(() => _state = _AiScannerState.loading);
    try {
      final saveResult = await AiDiagnosticCaseService().saveScan(
        aquariumId: selectedAquarium.id,
        result: result,
        imageBytes: imageBytes,
        mimeType: _mimeType ?? 'image/jpeg',
        nextCheckAt: nextCheckAt,
      );
      var reminderSaved = !options.scheduleReminder;
      if (options.scheduleReminder && nextCheckAt != null) {
        try {
          final reminder = await DatabaseService().addReminder(
            user.uid,
            selectedAquarium.id,
            AquariumReminder(
              id: '',
              tankId: selectedAquarium.id,
              title: l10n.aiCaseReminderTitle(result.problemName),
              taskType: ReminderTaskType.custom,
              dueDate: nextCheckAt,
            ),
          );
          final scheduleResult = await LocalReminderService.instance.schedule(
            ScheduledReminder(
              id: reminder.notificationId(),
              title: reminder.title,
              body: l10n.aiCaseReminderBody(selectedAquarium.name),
              date: reminder.dueDate,
            ),
          );
          reminderSaved =
              scheduleResult == NotificationScheduleResult.scheduled;
        } on Object catch (error, stackTrace) {
          debugPrint('AI case reminder could not be scheduled: $error');
          debugPrintStack(stackTrace: stackTrace);
        }
      }
      if (!mounted) return;
      setState(() => _state = _AiScannerState.success);
      context.showAppSnackBar(
        SnackBar(
          content: Text(
            !reminderSaved
                ? l10n.aiCaseSavedReminderPending
                : saveResult.photoStored
                ? l10n.aiCaseSaved
                : l10n.aiCaseSavedPhotoPending,
          ),
        ),
      );
    } on Object catch (error, stackTrace) {
      debugPrint('AI case save failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() => _state = _AiScannerState.success);
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.aiCaseSaveFailed('$error'))),
      );
    }
  }

  String _failureMessage(AppLocalizations l10n, AiDiagnosisException failure) =>
      _localizedAiScannerFailure(l10n, failure.failure);
}

String _localizedAiScannerFailure(
  AppLocalizations l10n,
  AiDiagnosisFailure failure,
) => switch (failure) {
  AiDiagnosisFailure.missingApiKey => l10n.scannerApiKeyMissing,
  AiDiagnosisFailure.invalidApiKey => l10n.scannerApiKeyInvalid,
  AiDiagnosisFailure.authenticationRequired =>
    l10n.scannerAuthenticationRequired,
  AiDiagnosisFailure.proRequired => l10n.scannerProRequired,
  AiDiagnosisFailure.backendConfiguration => l10n.scannerBackendConfiguration,
  AiDiagnosisFailure.network => l10n.scannerNetworkFailure,
  AiDiagnosisFailure.timeout => l10n.scannerAnalysisTimeout,
  AiDiagnosisFailure.overloaded => l10n.scannerServiceBusy,
  AiDiagnosisFailure.serviceUnavailable => l10n.scannerServiceUnavailable,
  AiDiagnosisFailure.invalidResponse => l10n.scannerInvalidResponse,
  AiDiagnosisFailure.requestFailed => l10n.scannerRequestFailure,
  AiDiagnosisFailure.invalidImage => l10n.scannerInvalidImage,
  AiDiagnosisFailure.unsupportedImage => l10n.scannerUnsupportedImage,
  AiDiagnosisFailure.cameraPermissionDenied =>
    l10n.scannerCameraPermissionDenied,
  AiDiagnosisFailure.cameraUnavailable => l10n.scannerCameraUnavailable,
  AiDiagnosisFailure.imagePicker => l10n.scannerPhotoPickerFailure,
  AiDiagnosisFailure.unavailable => l10n.scannerUnexpectedFailure,
};

class _ScannerLoadingCard extends StatelessWidget {
  const _ScannerLoadingCard({
    required this.title,
    required this.description,
    super.key,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(description),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _ScannerErrorCard extends StatelessWidget {
  const _ScannerErrorCard({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    this.debugDetails,
    super.key,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;
  final String? debugDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.scannerErrorTitle,
              style: TextStyle(
                color: colors.onErrorContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(message, style: TextStyle(color: colors.onErrorContainer)),
            if (kDebugMode && debugDetails != null) ...[
              const SizedBox(height: 10),
              Text(
                l10n.scannerDebugDetails,
                style: TextStyle(
                  color: colors.onErrorContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              SelectableText(
                debugDetails!,
                style: TextStyle(
                  color: colors.onErrorContainer,
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiagnosisResultCard extends StatelessWidget {
  const _DiagnosisResultCard({
    required this.result,
    required this.imageBytes,
    required this.onSave,
    super.key,
  });

  final AiDiagnosisResult result;
  final Uint8List imageBytes;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final category = switch (result.category) {
      AiDiagnosisCategory.fishDisease => l10n.scannerCategoryFishDisease,
      AiDiagnosisCategory.plantIssue => l10n.scannerCategoryPlantIssue,
      AiDiagnosisCategory.algae => l10n.scannerCategoryAlgae,
      AiDiagnosisCategory.other => l10n.scannerCategoryOther,
    };
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 180,
                child: Image.memory(imageBytes, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.health_and_safety_outlined),
                  label: Text(category),
                ),
                Text(
                  l10n.scannerConfidence(result.confidence),
                  style: theme.textTheme.labelLarge,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              result.problemName,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: result.confidence / 100,
              minHeight: 7,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 16),
            Text(result.summary),
            const SizedBox(height: 18),
            Text(
              l10n.actionPlanTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...result.actions.indexed.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(radius: 12, child: Text('${entry.$1 + 1}')),
                    const SizedBox(width: 10),
                    Expanded(child: Text(entry.$2)),
                  ],
                ),
              ),
            ),
            const Divider(height: 24),
            Text(
              l10n.scannerCareNotice,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: Text(l10n.aiCaseSaveToAquarium),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiCaseSaveOptions {
  const _AiCaseSaveOptions({
    required this.aquariumId,
    required this.scheduleReminder,
    required this.reminderDays,
  });

  final String aquariumId;
  final bool scheduleReminder;
  final int reminderDays;
}

class _AiCaseSaveDialog extends StatefulWidget {
  const _AiCaseSaveDialog({
    required this.aquariums,
    required this.activeAquariumId,
  });

  final List<models.AquariumProfile> aquariums;
  final String activeAquariumId;

  @override
  State<_AiCaseSaveDialog> createState() => _AiCaseSaveDialogState();
}

class _AiCaseSaveDialogState extends State<_AiCaseSaveDialog> {
  late String _aquariumId;
  bool _scheduleReminder = true;
  int _reminderDays = 7;

  @override
  void initState() {
    super.initState();
    _aquariumId =
        widget.aquariums.any((item) => item.id == widget.activeAquariumId)
        ? widget.activeAquariumId
        : widget.aquariums.first.id;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.aiCaseSaveToAquarium),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _aquariumId,
            decoration: InputDecoration(labelText: l10n.chooseAquarium),
            items: widget.aquariums
                .map(
                  (aquarium) => DropdownMenuItem(
                    value: aquarium.id,
                    child: Text(aquarium.name),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _aquariumId = value);
            },
          ),
          const SizedBox(height: 12),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: _scheduleReminder,
            onChanged: (value) => setState(() => _scheduleReminder = value),
            title: Text(l10n.aiCaseScheduleControl),
            subtitle: Text(l10n.aiCaseScheduleControlHint),
          ),
          if (_scheduleReminder) ...[
            const SizedBox(height: 4),
            DropdownButtonFormField<int>(
              initialValue: _reminderDays,
              decoration: InputDecoration(labelText: l10n.aiCaseReminderAfter),
              items: [1, 3, 7, 14, 30]
                  .map(
                    (days) => DropdownMenuItem(
                      value: days,
                      child: Text(l10n.aiCaseReminderDays(days)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _reminderDays = value);
              },
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(
            context,
            _AiCaseSaveOptions(
              aquariumId: _aquariumId,
              scheduleReminder: _scheduleReminder,
              reminderDays: _reminderDays,
            ),
          ),
          icon: const Icon(Icons.bookmark_added_outlined),
          label: Text(l10n.save),
        ),
      ],
    );
  }
}

// ===========================
// PROFIL
// ===========================

class ProfilePage extends StatelessWidget {
  const ProfilePage({this.updateService, super.key});

  final AppUpdateService? updateService;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final updates = updateService ?? AppUpdateService.instance;
    final proService = context.watch<ProAccessService>();
    final theme = Theme.of(context);
    final activeAquarium = context
        .watch<models.AquariumProvider>()
        .selectedAquarium;
    if (proService.trialExpired) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted || !proService.consumeTrialExpired()) return;
        ProPaywallDialog.show(context);
      });
    }

    return _PageContainer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.profileTitle,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.profileSubtitle,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const _ProfileHeader(),
            const SizedBox(height: 24),
            const _ProfileDisplayNameTile(),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.card_giftcard_outlined,
              title: l10n.referralTitle,
              subtitle: l10n.referralSubtitle,
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => const ReferralScreen()),
              ),
            ),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.support_agent_outlined,
              title: l10n.helpCenterTitle,
              subtitle: l10n.helpCenterSubtitle,
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => const HelpCenterScreen()),
              ),
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: l10n.activeAquariumSection),
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.water,
              title: activeAquarium?.name ?? l10n.noActiveAquarium,
              subtitle: activeAquarium == null
                  ? l10n.addAquariumToStart
                  : '${activeAquarium.volumeNetLiters.round()} L · ${_localizedTankType(l10n, activeAquarium.type)}',
              onTap: () => _openAquariumManagement(context),
            ),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.add_circle_outline,
              title: l10n.addNewAquarium,
              subtitle: context.watch<ProAccessService>().isProUser
                  ? l10n.proPlanUnlimitedAquariums
                  : l10n.freePlan,
              onTap: () => _openAquariumManagement(context),
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: l10n.settings),
            const SizedBox(height: 12),
            const _ExperienceModeTile(),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.tune,
              title: l10n.moduleVisibilityTitle,
              subtitle: l10n.moduleVisibilitySubtitle,
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => const ModuleVisibilityScreen(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.notifications_none,
              title: l10n.notifications,
              subtitle: l10n.notificationsSubtitle,
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationSettingsScreen(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const _ThemeModeTile(),
            const SizedBox(height: 10),
            const _LocaleTile(),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.cloud_sync_outlined,
              title: l10n.cloudBackupSyncTitle,
              subtitle: l10n.cloudBackupSyncSubtitle,
              onTap: () => _showCloudSyncDialog(context),
            ),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.logout,
              title: l10n.logOut,
              subtitle: l10n.logOutSubtitle,
              onTap: () => _signOut(context),
            ),
            if (safeFirebaseCurrentUser('ProfilePage')
                case final adminCandidate?) ...[
              const SizedBox(height: 10),
              _AdminPanelTile(userId: adminCandidate.uid),
            ],
            const SizedBox(height: 24),
            _SettingsTile(
              icon: Icons.system_update_alt,
              title: l10n.appUpdateCheckAction,
              subtitle: l10n.appUpdateCheckSubtitle,
              onTap: () => unawaited(
                updates.checkAndPrompt(
                  context,
                  forceCheck: true,
                  showFeedback: true,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const SizedBox(height: 28),
            const AppVersionWidget(),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    context.showAppSnackBar(SnackBar(content: Text(message)));
  }

  void _showCloudSyncDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.cloud_done_outlined,
          color: Theme.of(context).colorScheme.primary,
          size: 36,
        ),
        title: Text(l10n.cloudBackupSyncTitle),
        content: FutureBuilder<DateTime?>(
          future: FirestoreSyncStatus.getLastSuccessfulSync(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final syncedAt = snapshot.data;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.cloudSyncDescription, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text(
                  '${l10n.lastSyncLabel} ${syncedAt == null ? l10n.lastSyncNone : _formatSyncDateTime(syncedAt)}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          },
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
  }

  void _openAquariumManagement(BuildContext context) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const AquariumManagementScreen()),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    try {
      await AuthService().signOut();
      if (context.mounted) {
        await Navigator.of(context)
            .pushNamedAndRemoveUntil('/login', (_) => false);
      }
    } on AuthException catch (error) {
      if (context.mounted) _showMessage(context, error.message);
    }
  }
}

// ===========================
// WSPÓLNE KOMPONENTY UI
// ===========================

class _PageContainer extends StatelessWidget {
  const _PageContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = constraints.maxWidth < 600
            ? constraints.maxWidth
            : 600.0;

        return ColoredBox(
          color: const Color(0xFF04131C),
          child: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(width: contentWidth, child: child),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
              fontSize: 11,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w800,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontWeight: FontWeight.bold,
        fontSize: 18,
      ),
    );
  }
}

String _dashboardGreeting(User? user, String languageCode) {
  final displayName = user?.displayName?.trim();
  final emailName = user?.email?.split('@').first.trim();
  final name = displayName != null && displayName.isNotEmpty
      ? displayName
      : emailName != null && emailName.isNotEmpty
      ? emailName
      : null;
  if (name == null) return languageCode == 'pl' ? 'Cześć! 👋' : 'Hello! 👋';
  return languageCode == 'pl' ? 'Cześć, $name! 👋' : 'Hello, $name! 👋';
}

class WaterParametersCard extends StatelessWidget {
  const WaterParametersCard({required this.test, super.key});

  final models.WaterTest? test;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: test == null
            ? Column(
                children: [
                  Icon(
                    Icons.science_outlined,
                    color: Colors.teal.shade700,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.noSavedMeasurements,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.addFirstTestTrack, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WaterTestScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.add_chart_outlined),
                    label: Text(l10n.addFirstMeasurement),
                  ),
                ],
              )
            : Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final parameter in WaterParameter.values)
                    if (waterValue(test!, parameter) case final value?)
                      _ParameterChip(
                        parameter: parameter,
                        value: value,
                        assessment: assessWaterValue(parameter, value),
                        test: test!,
                      ),
                ],
              ),
      ),
    );
  }
}

class _ParameterChip extends StatelessWidget {
  const _ParameterChip({
    required this.parameter,
    required this.value,
    required this.assessment,
    required this.test,
  });

  final WaterParameter parameter;
  final double value;
  final WaterAssessment assessment;
  final models.WaterTest test;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final standard = waterStandards[parameter]!;
    final isCritical = assessment.status == WaterStatus.critical;
    final isWarning =
        assessment.status == WaterStatus.warning &&
        parameter != WaterParameter.tds;
    final accent = isCritical
        ? colors.error
        : isWarning
        ? Colors.amber.shade700
        : colors.primary;
    final background = isCritical
        ? colors.errorContainer.withValues(alpha: 0.52)
        : isWarning
        ? Colors.amber.withValues(alpha: 0.16)
        : colors.primaryContainer.withValues(alpha: 0.45);
    final label = parameter == WaterParameter.temp
        ? l10n.temperature
        : parameter == WaterParameter.nh3Nh4
        ? l10n.ammoniaParameterLabel
        : parameter == WaterParameter.co2
        ? l10n.co2Label
        : standard.label;
    final unit = standard.unit;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showWaterParameterSheet(
          context,
          test: test,
          parameter: parameter,
          value: value,
          assessment: assessment,
        ),
        child: Container(
          constraints: const BoxConstraints(minWidth: 108),
          padding: const EdgeInsets.fromLTRB(11, 9, 8, 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: accent.withValues(
                alpha: isWarning || isCritical ? 0.85 : 0.30,
              ),
              width: isWarning || isCritical ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isWarning || isCritical) ...[
                        Icon(
                          isCritical
                              ? Icons.error_outline
                              : Icons.warning_amber_rounded,
                          size: 15,
                          color: accent,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        label,
                        style: TextStyle(
                          color: accent,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${value.toStringAsFixed(parameter == WaterParameter.tds ? 0 : 1)}${unit.isEmpty ? '' : ' $unit'}',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showWaterParameterSheet(
  BuildContext context, {
  required models.WaterTest test,
  required WaterParameter parameter,
  required double value,
  required WaterAssessment assessment,
}) {
  final l10n = AppLocalizations.of(context)!;
  final standard = waterStandards[parameter]!;
  final isCritical = assessment.status == WaterStatus.critical;
  final isGood = assessment.isGood;
  final range = standard.hasUniversalOptimalRange
      ? '${standard.optimalMin.toStringAsFixed(standard.optimalMin % 1 == 0 ? 0 : 2)}–'
            '${standard.optimalMax.toStringAsFixed(standard.optimalMax % 1 == 0 ? 0 : 2)}'
            '${standard.unit.isEmpty ? '' : ' ${standard.unit}'}'
      : l10n.noUniversalRange;
  final status = isCritical
      ? l10n.parameterCritical
      : isGood
      ? l10n.waterAssessmentNormal
      : value < standard.optimalMin
      ? l10n.parameterTooLow
      : l10n.parameterTooHigh;
  final label = parameter == WaterParameter.temp
      ? l10n.temperature
      : parameter == WaterParameter.co2
      ? l10n.co2Label
      : parameter == WaterParameter.nh3Nh4
      ? l10n.ammoniaParameterLabel
      : standard.label;
  final unit = standard.unit.isEmpty ? '' : ' ${standard.unit}';
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(sheetContext).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(label, style: Theme.of(sheetContext).textTheme.headlineSmall),
            const SizedBox(height: 16),
            _WaterDetailLine(label: l10n.measuredValue, value: '$value$unit'),
            _WaterDetailLine(label: l10n.recommendedRange, value: range),
            _WaterDetailLine(label: l10n.assessmentStatus, value: status),
            const SizedBox(height: 16),
            Text(
              l10n.parameterAdvice,
              style: Theme.of(sheetContext).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(waterAssessmentMessage(l10n, assessment)),
          ],
        ),
      ),
    ),
  );
}

void _showWaterAlertsSheet(
  BuildContext context,
  models.WaterTest test,
  List<WaterAssessment> alerts,
) {
  final l10n = AppLocalizations.of(context)!;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            l10n.viewAllWaterAlerts,
            style: Theme.of(sheetContext).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          for (final alert in alerts)
            Card(
              child: ListTile(
                leading: Icon(
                  alert.status == WaterStatus.critical
                      ? Icons.error_outline
                      : Icons.warning_amber_rounded,
                  color: alert.status == WaterStatus.critical
                      ? Theme.of(sheetContext).colorScheme.error
                      : Colors.amber.shade700,
                ),
                title: Text(
                  alert.parameter == null
                      ? waterAssessmentLabel(l10n, alert)
                      : waterStandards[alert.parameter]!.label,
                ),
                subtitle: Text(waterAssessmentMessage(l10n, alert)),
                trailing: alert.parameter == null
                    ? null
                    : const Icon(Icons.chevron_right),
                onTap: alert.parameter == null
                    ? null
                    : () {
                        final value = waterValue(test, alert.parameter!);
                        if (value == null) return;
                        Navigator.pop(sheetContext);
                        _showWaterParameterSheet(
                          context,
                          test: test,
                          parameter: alert.parameter!,
                          value: value,
                          assessment: alert,
                        );
                      },
              ),
            ),
        ],
      ),
    ),
  );
}

class _WaterDetailLine extends StatelessWidget {
  const _WaterDetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onTap,
    this.premium = false,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onTap;
  final bool premium;

  @override
  Widget build(BuildContext context) {
    final isProUser = context.watch<ProAccessService>().isProUser;
    final showProBadge = premium && !isProUser;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withAlpha(25),
                  foregroundColor: color,
                  child: Icon(icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ),
                if (showProBadge) const _ProBadge(),
              ],
            ),
            const SizedBox(height: 12),
            Text(description),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: premium && !isProUser
                    ? () => ProPaywallDialog.show(context, headline: title)
                    : onTap,
                child: Text(buttonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _localizedTankType(AppLocalizations l10n, models.TankType type) =>
    switch (type) {
      models.TankType.freshwater => l10n.freshwaterType,
      models.TankType.marine => l10n.saltwaterType,
      models.TankType.planted => l10n.plantedTankType,
      models.TankType.biotope => l10n.biotopeTankType,
      models.TankType.shrimp => l10n.shrimpTankType,
    };

class _AdminPanelTile extends StatelessWidget {
  const _AdminPanelTile({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) => StreamBuilder<bool>(
    stream: AdminService().watchAdminAccess(userId),
    builder: (context, snapshot) {
      final user = (id: userId, isAdmin: snapshot.data == true);
      final l10n = AppLocalizations.of(context)!;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (user.isAdmin)
            _SettingsTile(
              icon: Icons.admin_panel_settings,
              title: l10n.adminDashboardTitle,
              subtitle: l10n.adminDashboardSubtitle,
              onTap: () async {
                final currentUserId = safeFirebaseCurrentUser('AdminPanelTile')
                    ?.uid;
                final hasAccess =
                    currentUserId == user.id &&
                    await AdminService().isCurrentUserAdmin();
                if (!context.mounted) return;
                if (!hasAccess ||
                    safeFirebaseCurrentUser('AdminPanelTile')?.uid != user.id) {
                  context.showAppSnackBar(
                    SnackBar(content: Text(l10n.adminAccessDenied)),
                  );
                  return;
                }
                await Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const AdminDashboardScreen(),
                  ),
                );
              },
            ),
        ],
      );
    },
  );
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isProUser = context.watch<ProAccessService>().isProUser;
    return StreamBuilder<User?>(
      stream: safeFirebaseUserChanges('ProfileHeader'),
      initialData: safeFirebaseCurrentUser('ProfileHeader'),
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null) return const SizedBox.shrink();
        final displayName = user.displayName?.trim();
        final email = user.email?.trim();
        final hasDisplayName = displayName?.isNotEmpty == true;
        final hasEmail = email?.isNotEmpty == true;
        final accountName = hasDisplayName
            ? displayName!
            : hasEmail
            ? email!
            : l10n.signedInAccount;
        final initial = hasDisplayName
            ? displayName![0].toUpperCase()
            : hasEmail
            ? email![0].toUpperCase()
            : '?';
        final statusColor = isProUser
            ? colorScheme.tertiaryContainer
            : colorScheme.surfaceContainerHighest;
        final statusForegroundColor = isProUser
            ? colorScheme.onTertiaryContainer
            : colorScheme.onSurfaceVariant;
        return Card(
          child: ListTile(
            isThreeLine: true,
            leading: SizedBox(
              width: 48,
              height: 48,
              child: ClipOval(
                child: user.photoURL == null || user.photoURL!.isEmpty
                    ? CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text(
                          initial,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : Image.network(
                        user.photoURL!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => CircleAvatar(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primaryContainer,
                          child: Text(
                            initial,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
            title: Text(accountName),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasDisplayName && hasEmail)
                  Text(
                    email!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 8),
                Material(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: isProUser
                        ? null
                        : () => ProPaywallDialog.show(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isProUser
                                ? Icons.verified_outlined
                                : Icons.workspace_premium_outlined,
                            size: 14,
                            color: statusForegroundColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isProUser ? 'PRO' : l10n.freePlan,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: statusForegroundColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileDisplayNameTile extends StatelessWidget {
  const _ProfileDisplayNameTile();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: safeFirebaseUserChanges('ProfileDisplayNameTile'),
      initialData: safeFirebaseCurrentUser('ProfileDisplayNameTile'),
      builder: (context, snapshot) {
        final displayName = snapshot.data?.displayName?.trim();
        return _SettingsTile(
          icon: Icons.person_outline,
          title: displayName == null || displayName.isEmpty
              ? AppLocalizations.of(context)!.setProfileName
              : displayName,
          subtitle: AppLocalizations.of(context)!.nameDisplayedOnDashboard,
          onTap: () => _editProfileDisplayName(context, displayName ?? ''),
        );
      },
    );
  }
}

Future<void> _editProfileDisplayName(
  BuildContext context,
  String currentName,
) async {
  final l10n = AppLocalizations.of(context)!;
  final controller = TextEditingController(text: currentName);
  final name = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.editProfileName),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: l10n.profileNameLabel),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  controller.dispose();
  if (name == null || name.isEmpty) return;

  try {
    final user = safeFirebaseCurrentUser('EditProfileDisplayName');
    if (user == null) {
      throw StateError(l10n.signInToChangeProfileName);
    }
    await user.updateDisplayName(name);
    await user.reload();
    if (context.mounted) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.profileNameSaved(name))),
      );
    }
  } on Object catch (error) {
    if (context.mounted) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.profileNameSaveFailed(error.toString()))),
      );
    }
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: Colors.teal.shade700),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _ThemeModeTile extends StatelessWidget {
  const _ThemeModeTile();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<ThemeController>();
    final modeLabel = switch (controller.themeMode) {
      ThemeMode.system => l10n.system,
      ThemeMode.light => l10n.light,
      ThemeMode.dark => l10n.dark,
    };
    return Card(
      child: ListTile(
        onTap: () => _showThemeModePicker(context, controller),
        leading: Icon(
          Icons.palette_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(l10n.theme, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${l10n.system}, ${l10n.light}, ${l10n.dark}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(modeLabel),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more),
          ],
        ),
      ),
    );
  }
}

class _ExperienceModeTile extends StatelessWidget {
  const _ExperienceModeTile();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mode = context.watch<ExperienceModeController>().mode;
    final isBeginner = mode == ExperienceMode.beginner;
    return Card(
      child: ListTile(
        onTap: () => _showExperienceModePicker(
          context,
          context.read<ExperienceModeController>(),
        ),
        leading: Icon(
          Icons.school_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          l10n.experienceMode,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${isBeginner ? l10n.beginnerMode : l10n.advancedMode} · '
          '${isBeginner ? l10n.beginnerModeDescription : l10n.advancedModeDescription}\n'
          '${isBeginner ? l10n.beginnerModeGuidance : l10n.advancedModeGuidance}\n'
          '${l10n.modeChangeAnytimeHint}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.expand_more),
      ),
    );
  }
}

class _LocaleTile extends StatelessWidget {
  const _LocaleTile();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<LocaleController>();
    final selected = controller.locale?.languageCode == 'en' ? 'en' : 'pl';
    final languageLabel = selected == 'en' ? l10n.english : l10n.polish;
    return Card(
      child: ListTile(
        onTap: () => _showLocalePicker(context, controller, selected),
        leading: Icon(
          Icons.language,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          l10n.language,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(languageLabel),
        trailing: const Icon(Icons.expand_more),
      ),
    );
  }
}

Future<void> _showThemeModePicker(
  BuildContext context,
  ThemeController controller,
) async {
  final l10n = AppLocalizations.of(context)!;
  final selected = await showDialog<ThemeMode>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.theme),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeOption(
            title: l10n.system,
            selected: controller.themeMode == ThemeMode.system,
            onTap: () => Navigator.pop(dialogContext, ThemeMode.system),
          ),
          _ModeOption(
            title: l10n.light,
            selected: controller.themeMode == ThemeMode.light,
            onTap: () => Navigator.pop(dialogContext, ThemeMode.light),
          ),
          _ModeOption(
            title: l10n.dark,
            selected: controller.themeMode == ThemeMode.dark,
            onTap: () => Navigator.pop(dialogContext, ThemeMode.dark),
          ),
        ],
      ),
    ),
  );
  if (selected != null) controller.setThemeMode(selected);
}

Future<void> _showLocalePicker(
  BuildContext context,
  LocaleController controller,
  String currentLanguageCode,
) async {
  final l10n = AppLocalizations.of(context)!;
  final selected = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.language),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeOption(
            title: l10n.polish,
            selected: currentLanguageCode == 'pl',
            onTap: () => Navigator.pop(dialogContext, 'pl'),
          ),
          _ModeOption(
            title: l10n.english,
            selected: currentLanguageCode == 'en',
            onTap: () => Navigator.pop(dialogContext, 'en'),
          ),
        ],
      ),
    ),
  );
  if (selected != null) controller.setLocale(Locale(selected));
}

Future<void> _showExperienceModePicker(
  BuildContext context,
  ExperienceModeController controller,
) async {
  final l10n = AppLocalizations.of(context)!;
  final selected = await showDialog<ExperienceMode>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.experienceMode),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.experienceModeSubtitle),
          const SizedBox(height: 12),
          _ExperienceModeOption(
            title: l10n.beginnerMode,
            subtitle: l10n.beginnerModeDescription,
            selected: controller.mode == ExperienceMode.beginner,
            onTap: () => Navigator.pop(dialogContext, ExperienceMode.beginner),
          ),
          const SizedBox(height: 8),
          _ExperienceModeOption(
            title: l10n.advancedMode,
            subtitle: l10n.advancedModeDescription,
            selected: controller.mode == ExperienceMode.advanced,
            onTap: () => Navigator.pop(dialogContext, ExperienceMode.advanced),
          ),
        ],
      ),
    ),
  );
  if (selected == null) return;
  try {
    await controller.setMode(selected);
    if (context.mounted) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.experienceModeChanged)),
      );
    }
  } on Object catch (error, stackTrace) {
    debugPrint('Experience mode could not be saved: $error\n$stackTrace');
    if (context.mounted) {
      context.showAppSnackBar(
        SnackBar(content: Text(l10n.experienceModeSaveFailed)),
      );
    }
  }
}

class _ExperienceModeOption extends StatelessWidget {
  const _ExperienceModeOption({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final beginner = title == l10n.beginnerMode;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(
        '$subtitle\n${beginner ? l10n.beginnerModeGuidance : l10n.advancedModeGuidance}',
      ),
      isThreeLine: true,
      trailing: selected
          ? Icon(
              Icons.check_circle,
              color: Theme.of(context).colorScheme.primary,
            )
          : const Icon(Icons.circle_outlined),
      onTap: onTap,
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    trailing: selected
        ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
        : null,
    onTap: onTap,
  );
}

String _formatSyncDateTime(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '$day.$month.${value.year}, $hour:$minute';
}

class _ProCard extends StatelessWidget {
  const _ProCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isProUser = context.watch<ProAccessService>().isProUser;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : const Color(0xFFFFF7D6),
        border: isProUser
            ? Border.all(color: const Color(0xFFFFD166), width: 1.5)
            : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: isProUser ? null : () => ProPaywallDialog.show(context),
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            Icon(
              isProUser ? Icons.verified : Icons.auto_awesome,
              color: const Color(0xFFFFD166),
              size: 30,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isProUser ? l10n.aquaristProActive : l10n.freePlan,
                    style: TextStyle(
                      color: isDark
                          ? theme.colorScheme.onSurface
                          : const Color(0xFF064E3B),
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    isProUser ? l10n.allFeaturesUnlocked : l10n.unlockPremium,
                    style: TextStyle(
                      color: isDark
                          ? theme.colorScheme.onSurfaceVariant
                          : const Color(0xFF365314),
                    ),
                  ),
                ],
              ),
            ),
            if (!isProUser) const _ProBadge(),
          ],
        ),
      ),
    );
  }
}

class _PremiumBanner extends StatelessWidget {
  const _PremiumBanner();

  @override
  Widget build(BuildContext context) {
    return const _ProCard();
  }
}

class _ProBadge extends StatelessWidget {
  const _ProBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD166),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'PRO',
        style: TextStyle(
          color: Color(0xFF123D39),
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class AiSpeciesIdentificationCard extends StatelessWidget {
  const AiSpeciesIdentificationCard({
    required this.result,
    required this.imageBytes,
    super.key,
  });

  final AiScanResult result;
  final Uint8List imageBytes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (result.isMock) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.science_outlined,
                      size: 18,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l10n.mockAiUnavailable)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    imageBytes,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.recognizedSpecies(result.polishName),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${result.latinName} · ${result.type}',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text('pH ${result.ph}')),
                Chip(label: Text('${result.temperature}°C')),
                Chip(label: Text(result.difficulty)),
                Chip(
                  label: Text(
                    l10n.speciesMinimumVolumeFrom(result.minimumVolume),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(result.description),
            const SizedBox(height: 10),
            Text(
              l10n.livestockCompatibilityTitle,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(result.compatibility),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () =>
                  _showAddToAquariumSheet(context, result, imageBytes),
              icon: const Icon(Icons.playlist_add),
              label: Text(l10n.addSpeciesToStock),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showAddToAquariumSheet(
  BuildContext context,
  AiScanResult result,
  Uint8List imageBytes,
) async {
  final l10n = AppLocalizations.of(context)!;
  final user = safeFirebaseCurrentUser('ShowAddToAquariumSheet');
  if (user == null) {
    context.showAppSnackBar(SnackBar(content: Text(l10n.loginToAddSpecies)));
    return;
  }

  final aquarium = await showModalBottomSheet<AquariumModel>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _AquariumPickerSheet(),
  );
  if (aquarium == null || !context.mounted) return;

  context.read<models.AquariumProvider>().selectAquarium(aquarium.id);

  final count = await _showLivestockQuantityDialog(context, result);
  if (count == null || !context.mounted) return;

  try {
    await FirestoreService().addLivestockItem(
      aquarium.id,
      namePl: result.polishName,
      nameLatin: result.latinName,
      category: result.type,
      count: count,
      phRange: result.ph,
      tempRange: result.temperature,
      minTankVolume: result.minimumVolume,
      careNotes: result.description,
      photoUrl: 'data:image/jpeg;base64,${base64Encode(imageBytes)}',
    );
    if (!context.mounted) return;
    context.showAppSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        content: Text(
          l10n.addedSpeciesToAquarium(result.polishName, aquarium.name),
        ),
        action: SnackBarAction(
          label: l10n.viewLivestock,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AquariumDetailsScreen(aquarium: aquarium),
            ),
          ),
        ),
      ),
    );
  } on FirestoreServiceException catch (error) {
    if (context.mounted) {
      context.showAppSnackBar(SnackBar(content: Text(error.message)));
    }
  }
}

Future<int?> _showLivestockQuantityDialog(
  BuildContext context,
  AiScanResult result,
) {
  final l10n = AppLocalizations.of(context)!;
  var count = 1;
  return showDialog<int>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) => AlertDialog(
        title: Text(l10n.addSpeciesDialogTitle(result.polishName)),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: count > 1 ? () => setState(() => count--) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$count', style: Theme.of(context).textTheme.titleLarge),
            IconButton(
              onPressed: () => setState(() => count++),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, count),
            child: Text(l10n.add),
          ),
        ],
      ),
    ),
  );
}

class _AquariumPickerSheet extends StatefulWidget {
  const _AquariumPickerSheet();

  @override
  State<_AquariumPickerSheet> createState() => _AquariumPickerSheetState();
}

class _AquariumPickerSheetState extends State<_AquariumPickerSheet> {
  late final Future<List<AquariumModel>> _future = FirestoreService()
      .getAquariums()
      .first;
  bool _autoSelected = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FutureBuilder<List<AquariumModel>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Text(l10n.aquariumPickerLoadError('${snapshot.error}'));
            }
            final aquariums = snapshot.data ?? const <AquariumModel>[];
            if (aquariums.isEmpty) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.noAquariumYet),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.closeAction),
                  ),
                ],
              );
            }
            // Skip the list and use the only aquarium automatically.
            if (aquariums.length == 1 && !_autoSelected) {
              _autoSelected = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) Navigator.pop(context, aquariums.first);
              });
              return const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.chooseAquarium,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...aquariums.map(
                  (aquarium) => ListTile(
                    leading: const Icon(Icons.water_drop_outlined),
                    title: Text(aquarium.name),
                    subtitle: Text(
                      '${aquarium.capacityLiters.toStringAsFixed(0)} l',
                    ),
                    onTap: () => Navigator.pop(context, aquarium),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
