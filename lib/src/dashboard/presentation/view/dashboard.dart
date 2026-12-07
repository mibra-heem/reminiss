import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:iconly/iconly.dart';
import 'package:reminiss/core/utils/stream_utils.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('............ Dashboard .............');

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        const tabBasePaths = ['/chat', '/profile'];

        if (didPop) return;
        final currentLocation = GoRouterState.of(context).uri.toString();
        final isNestedRoute = tabBasePaths.any(
          (basePath) =>
              currentLocation.startsWith(basePath) &&
              currentLocation != basePath,
        );

        if (isNestedRoute) {
          context.pop();
        } else if (widget.shell.currentIndex != 0) {
          widget.shell.goBranch(0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: StreamBuilder<void>(
        stream: StreamUtils.getUserData(),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            debugPrint('......... ${snapshot.connectionState.name} ..........');
          }
          // if (snapshot.hasData && snapshot.data is LocalUser) {
          //   debugPrint('....... snapshot.hasData ........');
          //   final userProvider = context.read<UserProvider>();
          //   debugPrint('${userProvider.user}');
          //   if (userProvider.user != snapshot.data) {
          //     debugPrint('..... cacheUserData starting from Dashboard .......');
          //     userProvider.cacheUserData(snapshot.data!);
          //   } else {
          //     debugPrint('....... No need to cache user data is same ........');
          //   }
          // }
          if (snapshot.hasError) {
            debugPrint('Firestore error while Streaming: ${snapshot.error}');
          }
          final shell = widget.shell;
          return Scaffold(
            body: widget.shell,
            floatingActionButton: FloatingActionButton(
              onPressed: () {},
              backgroundColor: const Color(0xFFA2D5C6),
              shape: const CircleBorder(),
              child: const Icon(Icons.add),
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerDocked,
            bottomNavigationBar: BottomAppBar(
              shape: const CircularNotchedRectangle(),
              notchMargin: 6,
              height: 70,
              child: Padding(
                padding: const EdgeInsets.symmetric(),
                child: Row(
                  // mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: IconButton(
                              onPressed: () => shell.goBranch(0),
                              icon: Icon(
                                Icons.home_rounded,
                                color: shell.currentIndex == 0 ? Colors.teal : null,
                              ),
                            ),
                          ),
                          Expanded(
                            child: IconButton(
                              onPressed: () => shell.goBranch(1),
                              icon: Icon(
                                Icons.photo_library_rounded,
                                color: shell.currentIndex == 1 ? Colors.teal : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Right side icons
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            onPressed: () => shell.goBranch(2),
                            icon: Icon(
                              Icons.person_rounded,
                              color: shell.currentIndex == 2 ? Colors.teal : null,
                            ),
                          ),
                          IconButton(
                            onPressed: () => shell.goBranch(3),
                            icon: Icon(
                              Icons.settings_rounded,
                              color: shell.currentIndex == 3 ? Colors.teal : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
