import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'config/app_config.dart';
import 'config/theme.dart';
import 'routes.dart';
import 'services/notice_center.dart';

/// Sets up a global client object that can be used to talk to the server from
/// anywhere in our app. The client is generated from your server code
/// and is set up to connect to a Serverpod running on a local server on
/// the default port. You will need to modify this to connect to staging or
/// production servers.
/// In a larger app, you may want to use the dependency injection of your choice
/// instead of using a global client object. This is just a simple example.
late final Client client;

late String serverUrl;

/// The deploy's settings, from assets/config.json.
late final AppConfig appConfig;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The fonts ship with the app (assets/google_fonts) and load with the
  // settings, before the first frame, so text never swaps font after a page
  // appears.
  GoogleFonts.config.allowRuntimeFetching = false;
  final fonts = GoogleFonts.pendingFonts([
    for (final weight in [
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
    ]) ...[
      GoogleFonts.poppins(fontWeight: weight),
      GoogleFonts.inter(fontWeight: weight),
    ],
    GoogleFonts.montserrat(fontWeight: FontWeight.w700),
    GoogleFonts.montserrat(fontWeight: FontWeight.w900),
  ]);

  // When you are running the app on a physical device, you need to set the
  // server URL to the IP address of your computer. You can find the IP
  // address by running `ipconfig` on Windows or `ifconfig` on Mac/Linux.
  // You can set the variable when running or building your app like this:
  // E.g. `flutter run --dart-define=SERVER_URL=https://api.example.com/`
  const serverUrlFromEnv = String.fromEnvironment('SERVER_URL');
  // AppConfig loads the API server URL from the assets/config.json file.
  // When the app runs in a browser, this file is fetched from the server,
  // allowing the server to change the API URL at runtime.
  // This ensures the app always uses the correct API URL,
  // no matter which environment it is running in.
  final config = appConfig = await AppConfig.loadConfig();
  serverUrl = serverUrlFromEnv.isEmpty
      ? config.apiUrl ?? 'http://localhost:8080/'
      : serverUrlFromEnv;

  client = Client(serverUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();

  client.auth.initialize();

  // Pages opened with push show in the address bar, so the browser's back
  // button and the app's Back agree.
  GoRouter.optionURLReflectsImperativeAPIs = true;

  // The inbox listens while someone is signed in.
  void watchInbox() => client.auth.isAuthenticated
      ? NoticeCenter.instance.start()
      : NoticeCenter.instance.stop();
  client.auth.authInfoListenable.addListener(watchInbox);
  watchInbox();
  NoticeCenter.instance.changes.listen((notice) {
    if (notice == null) return;
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(notice.title),
        action: SnackBarAction(
          label: 'Open',
          onPressed: () => router.push('/inbox'),
        ),
      ),
    );
  });

  await fonts;
  runApp(const MyHomePage(title: 'FindMyStuff AI'));
}

/// Shows the newest notice wherever the person is in the app.
final messengerKey = GlobalKey<ScaffoldMessengerState>();

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FindMyStuff AI',
      scaffoldMessengerKey: messengerKey,
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
