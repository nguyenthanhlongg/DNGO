import 'package:get_it/get_it.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';
import '../services/auth/auth_service.dart';
import '../services/category_service.dart';
import '../services/mon_an_service.dart';
import '../services/nguyen_lieu_service.dart';
import '../services/gian_hang_service.dart';
import '../services/danh_muc_nguyen_lieu_service.dart';
import '../services/navigation_state_service.dart';
import '../services/khu_vuc_service.dart';
import '../services/cho_service.dart';
import '../services/chat_ai_service.dart';
import '../services/llm_chatbot_service.dart';
import '../services/search_service.dart';
import '../services/search_history_service.dart';
import '../services/cart_api_service.dart';
import '../services/order_service.dart';
import '../services/seller_order_service.dart';
import '../../feature/commerce/data/remote_cart_repository.dart';
import '../../feature/commerce/data/remote_order_repository.dart';
import '../../feature/commerce/domain/cart_repository.dart';
import '../../feature/commerce/domain/cart_use_cases.dart';
import '../../feature/commerce/domain/order_repository.dart';
import '../../feature/commerce/domain/order_use_cases.dart';
import '../../feature/login/data/remote_session_repository.dart';
import '../../feature/login/domain/session_repository.dart';
import '../../feature/login/domain/session_use_cases.dart';
import '../../feature/shop/presentation/shop_cubit.dart';
import '../utils/app_logger.dart';

/// Dependency Injection Container
/// Sử dụng GetIt để quản lý dependencies
final getIt = GetIt.instance;

/// Initialize all dependencies
Future<void> initDependencies() async {
  AppLogger.info('🚀 Initializing dependencies...');

  // ==================== Services ====================
  
  // Local Storage Service - Singleton
  final localStorageService = await LocalStorageService.getInstance();
  getIt.registerSingleton<LocalStorageService>(localStorageService);
  AppLogger.info('✅ LocalStorageService registered');

  // API Service - Singleton
  getIt.registerLazySingleton<ApiService>(
    () => ApiService(getIt<LocalStorageService>()),
  );
  AppLogger.info('✅ ApiService registered');

  // Auth Service - Singleton
  getIt.registerLazySingleton<AuthService>(
    () => AuthService(localStorage: getIt<LocalStorageService>()),
  );
  AppLogger.info('✅ AuthService registered');

  // Category Service - Singleton
  getIt.registerLazySingleton<CategoryService>(
    () => CategoryService(),
  );
  AppLogger.info('✅ CategoryService registered');

  // MonAn Service - Singleton
  getIt.registerLazySingleton<MonAnService>(
    () => MonAnService(),
  );
  AppLogger.info('✅ MonAnService registered');

  // NguyenLieu Service - Singleton
  getIt.registerLazySingleton<NguyenLieuService>(
    () => NguyenLieuService(),
  );
  AppLogger.info('✅ NguyenLieuService registered');

  // GianHang Service - Singleton
  getIt.registerLazySingleton<GianHangService>(
    () => GianHangService(),
  );
  AppLogger.info('✅ GianHangService registered');

  // DanhMucNguyenLieu Service - Singleton
  getIt.registerLazySingleton<DanhMucNguyenLieuService>(
    () => DanhMucNguyenLieuService(),
  );
  AppLogger.info('✅ DanhMucNguyenLieuService registered');

  // KhuVuc Service - Singleton
  getIt.registerLazySingleton<KhuVucService>(
    () => KhuVucService(getIt<AuthService>()),
  );
  AppLogger.info('✅ KhuVucService registered');

  // Cho Service - Singleton
  getIt.registerLazySingleton<ChoService>(
    () => ChoService(getIt<AuthService>()),
  );
  AppLogger.info('✅ ChoService registered');

  // ChatAI Service - Singleton
  getIt.registerLazySingleton<ChatAIService>(
    () => ChatAIService(),
  );
  AppLogger.info('✅ ChatAIService registered');

  // LLM Chatbot Service - Singleton
  getIt.registerLazySingleton<LlmChatbotService>(
    () => LlmChatbotService(chatAiService: getIt<ChatAIService>()),
  );
  AppLogger.info('âœ… LlmChatbotService registered');

  // Search Service - Singleton
  getIt.registerLazySingleton<SearchService>(
    () => SearchService(),
  );
  AppLogger.info('✅ SearchService registered');

  // SearchHistory Service - Singleton
  getIt.registerLazySingleton<SearchHistoryService>(
    () => SearchHistoryService(getIt<LocalStorageService>().prefs),
  );
  AppLogger.info('✅ SearchHistoryService registered');

  // Cart API Service - Singleton
  getIt.registerLazySingleton<CartApiService>(
    () => CartApiService(),
  );
  AppLogger.info('✅ CartApiService registered');

  // NavigationState Service - Singleton
  getIt.registerLazySingleton<NavigationStateService>(
    () => NavigationStateService(getIt<LocalStorageService>().prefs),
  );
  AppLogger.info('✅ NavigationStateService registered');

  getIt.registerLazySingleton<SessionRepository>(
    () => RemoteSessionRepository(getIt<AuthService>()),
  );
  getIt.registerLazySingleton<SessionUseCases>(
    () => SessionUseCases(getIt<SessionRepository>()),
  );

  getIt.registerLazySingleton<CartRepository>(
    () => RemoteCartRepository(getIt<CartApiService>(), getIt<NguyenLieuService>()),
  );
  getIt.registerLazySingleton<CartUseCases>(
    () => CartUseCases(getIt<CartRepository>()),
  );

  getIt.registerLazySingleton<OrderRepository>(
    () => RemoteOrderRepository(OrderService(), SellerOrderService()),
  );
  getIt.registerLazySingleton<OrderUseCases>(
    () => OrderUseCases(getIt<OrderRepository>()),
  );

  // Shop Cubit - Factory (new instance each time)
  getIt.registerFactory<ShopCubit>(
    () => ShopCubit(),
  );
  AppLogger.info('✅ ShopCubit registered');

  AppLogger.info('✅ All dependencies initialized successfully');
}

/// Clear all dependencies (useful for testing)
Future<void> clearDependencies() async {
  await getIt.reset();
  AppLogger.info('🧹 All dependencies cleared');
}

/// Check if a dependency is registered
bool isDependencyRegistered<T extends Object>() {
  return getIt.isRegistered<T>();
}

/// Get a registered dependency
T getDependency<T extends Object>() {
  return getIt<T>();
}

/// Unregister a specific dependency
void unregisterDependency<T extends Object>() {
  if (isDependencyRegistered<T>()) {
    getIt.unregister<T>();
    AppLogger.info('🗑️ ${T.toString()} unregistered');
  }
}
