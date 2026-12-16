import 'package:building_materials/features/cart/cubit/cart_cubit.dart';
import 'package:building_materials/features/cart/data/cart_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:logger/web.dart' show Logger;

import '../../features/auth/blocs/auth_cubit/auth_cubit.dart';
import '../../features/auth/blocs/user_cubit/user_cubit.dart';
import '../../features/app_version/data/app_version_repository.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/data/user_repository.dart';
import '../../features/category/cubit/category_cubit.dart';
import '../../features/category/data/category_repository.dart';
import '../../features/chat/cubit/chat_cubit.dart';
import '../../features/chat/data/chat_repository.dart';
import '../../features/company/cubit/company_cubit.dart';
import '../../features/company/data/company_repository.dart';
import '../../features/home/cubit/home_cubit.dart';
import '../../features/orders/cubit/admin_orders_cubit.dart';
import '../../features/orders/cubit/orders_cubit.dart';
import '../../features/orders/data/order_repository.dart';
import '../../features/posts/cubit/posts_cubit.dart';
import '../../features/posts/data/post_repository.dart';
import '../../features/services/data/repositories/services_repository.dart';
import '../../features/services/presentation/bloc/services_cubit.dart';
import '../../features/setting/cubit/profile_cubit.dart';
import '../../features/setting/cubit/registered_users_cubit.dart';
import '../../features/setting/data/profile_repository.dart';
import '../../features/setting/data/registered_users_repository.dart';
import '../../features/tools/cubit/tools_cubit.dart';
import '../../features/tools/data/tool_repository.dart';
import '../helpers/helper_user.dart';
import '../networking/network_info.dart';
import '../services/app_review_service.dart';
import '../services/deep_link/deep_link_deferral_coordinator.dart';
import '../services/deep_link/deep_link_router_handler.dart';
import '../services/deep_link/deep_link_service.dart';
import '../services/notifications/fcm_offers_topic_service.dart';
import '../services/notifications/notification_service.dart';

final getIt = GetIt.instance;
final Logger logger = Logger();

Future<void> initServiceLocator() async {
  ///* ------------------------------ Cubits --------------------------*//

  getIt.registerFactory(
    () => AuthCubit(
      authRepository: getIt<BaseAuthRepository>(),
      userRepository: getIt<BaseUserRepository>(),
    ),
  );
  getIt.registerFactory(
    () => ToolsCubit(
      userHelper: getIt<UserHelper>(),
      auth: getIt<FirebaseAuth>(),
      toolRepository: getIt<BaseToolRepository>(),
    ),
  );
  getIt.registerFactory(
    () => CategoryCubit(
      userHelper: getIt<UserHelper>(),
      auth: getIt<FirebaseAuth>(),
      categoryRepository: getIt<BaseCategoryRepository>(),
    ),
  );
  getIt.registerFactory(
    () => CompanyCubit(
      userHelper: getIt<UserHelper>(),
      auth: getIt<FirebaseAuth>(),
      companyRepository: getIt<BaseCompanyRepository>(),
    ),
  );
  getIt.registerLazySingleton<BaseCartRepository>(
    () => CartRepositoryImpl(
      fireStore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton(
    () => CartCubit(
      cartRepository: getIt<BaseCartRepository>(),
      firebaseAuth: getIt<FirebaseAuth>(),
    ),
  );
  getIt.registerFactory(() => HomeCubit(categoryRepository: getIt<BaseCategoryRepository>()));
  getIt.registerFactory(() => UserCubit(userRepository: getIt<BaseUserRepository>()));
  getIt.registerFactory(
    () => ProfileCubit(
      userHelper: getIt<UserHelper>(),
      auth: getIt<FirebaseAuth>(),
      profileRepository: getIt<BaseProfileRepository>(),
    ),
  );
  getIt.registerFactory(
    () => RegisteredUsersCubit(
      registeredUsersRepository: getIt<BaseRegisteredUsersRepository>(),
    ),
  );
  getIt.registerFactory(
    () => PostsCubit(
      userHelper: getIt<UserHelper>(),
      auth: getIt<FirebaseAuth>(),
      postsRepository: getIt<BasePostsRepository>(),
      notificationService: getIt<NotificationService>(),
    ),
  );
  getIt.registerFactory(
    () => ServicesCubit(
      auth: getIt<FirebaseAuth>(),
      servicesRepository: getIt<BaseServicesRepository>(),
    ),
  );
  getIt.registerFactory(
    () => ChatCubit(chatRepository: getIt<ChatRepository>(), auth: getIt<FirebaseAuth>()),
  );
  getIt.registerFactory(
    () => OrdersCubit(
      orderRepository: getIt<BaseOrderRepository>(),
      auth: getIt<FirebaseAuth>(),
      userHelper: getIt<UserHelper>(),
    ),
  );
  getIt.registerFactory(
    () => AdminOrdersCubit(
      orderRepository: getIt<BaseOrderRepository>(),
      auth: getIt<FirebaseAuth>(),
      userHelper: getIt<UserHelper>(),
      notificationService: getIt<NotificationService>(),
    ),
  );

  ///* ------------------------------ Repository --------------------------*//
  getIt.registerLazySingleton<BaseAppVersionRepository>(
    () => AppVersionRepositoryImpl(
      fireStore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<BaseAuthRepository>(
    () => AuthRepositoryImpl(
      firebaseAuth: getIt<FirebaseAuth>(),
      fireStore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<BaseUserRepository>(
    () => UserRepositoryImpl(
      firebaseAuth: getIt<FirebaseAuth>(),
      fireStore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<BasePostsRepository>(
    () => PostRepositoryImpl(
      fireStore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<BaseServicesRepository>(
    () => ServicesRepositoryImpl(
      fireStore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<BaseProfileRepository>(
    () => ProfileRepositoryImpl(
      auth: getIt<FirebaseAuth>(),
      googleSignIn: getIt<GoogleSignIn>(),
      fireStore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<BaseRegisteredUsersRepository>(
    () => RegisteredUsersRepositoryImpl(
      fireStore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<BaseToolRepository>(
    () => ToolRepositoryImpl(
      fireStore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<BaseCategoryRepository>(
    () => CategoryRepositoryImpl(
      fireStore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
      toolRepository: getIt<BaseToolRepository>(),
    ),
  );
  getIt.registerLazySingleton<BaseCompanyRepository>(
    () => CompanyRepositoryImpl(
      fireStore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
      toolRepository: getIt<BaseToolRepository>(),
    ),
  );
  getIt.registerLazySingleton<ChatRepository>(
    () => ChatRepository(
      userHelper: getIt<UserHelper>(),
      auth: getIt<FirebaseAuth>(),
      fireStore: getIt<FirebaseFirestore>(),
    ),
  );
  getIt.registerLazySingleton<BaseOrderRepository>(
    () => OrderRepositoryImpl(
      fireStore: getIt<FirebaseFirestore>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  ///* ------------------------------ External --------------------------*//

  getIt.registerLazySingleton(() => InternetConnectionChecker.createInstance());
  getIt.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(getIt()));
  getIt.registerLazySingleton(() => FirebaseFirestore.instance);
  getIt.registerLazySingleton(() => FirebaseAuth.instance);
  getIt.registerLazySingleton(() => FirebaseStorage.instance);
  getIt.registerLazySingleton(() => FirebaseMessaging.instance);
  getIt.registerLazySingleton(() => GoogleSignIn());
  getIt.registerLazySingleton(() => UserHelper());
  getIt.registerLazySingleton(() => NotificationService());
  getIt.registerLazySingleton(() => FcmOffersTopicService());
  getIt.registerLazySingleton(() => AppReviewService());
  getIt.registerLazySingleton(() => DeepLinkService());
  getIt.registerLazySingleton(() => DeepLinkDeferralCoordinator());
  getIt.registerLazySingleton(() => DeepLinkRouterHandler());
}
