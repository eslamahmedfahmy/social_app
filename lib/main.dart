// ignore_for_file: use_key_in_widget_constructors, must_be_immutable

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'firebase_options.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/layout/Home/cubit/home_cubit.dart';
import 'package:social_app/layout/Home/cubit/home_states.dart';
import 'package:social_app/layout/Home/home_layout.dart';
import 'package:social_app/layout/users/cubit/users_cubit.dart';
import 'package:social_app/modules/login/login_screen.dart';
import 'package:social_app/modules/new_post/cubit/posts_cubit.dart';
import 'package:social_app/modules/notification/notification_screen.dart';
import 'package:social_app/modules/profile/cubit/profile_cubit.dart';
import 'package:social_app/shared/bloc_observer.dart';
import 'package:social_app/shared/components/constants.dart';
import 'package:social_app/shared/network/local/cache_helper.dart';
import 'package:social_app/shared/styles/themes.dart';

void requestPermissions()async{
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    debugPrint('User granted permission');
  } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
    debugPrint('User granted provisional permission');
  } else {
    debugPrint('User declined or has not accepted permission');
  }
}


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = MyBlocObserver();
  await CacheHelper.init();
  // On web the app has to be told which Firebase app it is: the web build has
  // no google-services.json, so it uses the web app registered in the same
  // project. Mobile keeps reading its own platform config files.
  await Firebase.initializeApp(
    options: kIsWeb ? DefaultFirebaseOptions.web : null,
  );
  // Push is only wired up on mobile: on web a token needs a VAPID key and a
  // service worker, and topic subscriptions are not supported there. The web
  // build is for screenshots, so it skips the push setup entirely.
  if (!kIsWeb) {
    // ignore: deprecated_member_use
    deviceToken=await FirebaseMessaging.instance.getToken();

    FirebaseMessaging.onMessage.listen(firebaseMessaging);
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    requestPermissions();
  }
  // FirebaseMessaging.instance.onTokenRefresh.listen((event) { });
  // FirebaseMessaging.instance.unsubscribeFromTopic('requestsNotification');

  debugPrint(deviceToken);
  bool? isDark= CacheHelper.getData(key: 'isDark',);
  myId =CacheHelper.getData(key: "uId");
  notification =CacheHelper.getData(key: "notification");
  notification=notification??true;
  if(notification! && !kIsWeb){
    FirebaseMessaging.instance.subscribeToTopic('notification');
  }

  Widget startWidget;
  if(myId!=null){
    startWidget=HomeLayout();
  }else {startWidget=LoginScreen();}


  runApp( MyApp(startWidget,isDark));
}


// ./gradlew signingReport
class MyApp extends StatelessWidget {
  Widget startWidget;
  bool? isDark;
  MyApp(this.startWidget,this.isDark);
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {


    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context)=>HomeCubit()
            ..getMyData()
            ..getPosts(20)
            ..streamNotification()
            ..changeMode(fromCache: isDark),
        ),
        BlocProvider(
            create: (context)=>ProfileCubit()
        ),
        BlocProvider(
          create: (context)=>PostsCubit(),
        ),
        BlocProvider(
          create: (context)=>UsersCubit()
            ..streamGetUsersData()
            ..streamFriends()
            ..streamRequests(),
        ),
      ],
      child: BlocConsumer<HomeCubit,HomeStates>(
        listener: (context,states){},
        builder: (context,states){
          return  MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: HomeCubit.get(context).isDark?ThemeMode.dark:ThemeMode.light,
            home: startWidget,
          );
        },
      ),
    );
  }
}

