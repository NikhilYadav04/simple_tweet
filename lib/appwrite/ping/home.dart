import 'package:flutter/material.dart';
import 'package:twitter_clone/appwrite/data/models/log.dart';
import 'package:twitter_clone/appwrite/data/models/status.dart';
import 'package:twitter_clone/appwrite/data/repository/appwrite_repository.dart';
import 'package:twitter_clone/appwrite/ui/components/checkered_background.dart';
import 'package:twitter_clone/appwrite/ui/components/collapsible_bottomsheet.dart';
import 'package:twitter_clone/appwrite/ui/components/connection_status_view.dart';
import 'package:twitter_clone/appwrite/ui/components/getting_started_cards.dart';
import 'package:twitter_clone/appwrite/ui/components/top_platform_view.dart';
import 'package:twitter_clone/appwrite/utils/extensions/build_context.dart';

class AppwriteStarterKit extends StatefulWidget {
  const AppwriteStarterKit({super.key});

  @override
  State<AppwriteStarterKit> createState() => _AppwriteStarterKit();
}

class _AppwriteStarterKit extends State<AppwriteStarterKit> {
  final List<Log> _logs = [];
  Status _status = Status.idle;
  final AppwriteRepository _repository = AppwriteRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CheckeredBackground(
        child: SafeArea(
          minimum: EdgeInsets.only(
              top: context.isExtraWideScreen
                  ? 156
                  : context.isLargeScreen
                      ? 24
                      : 32),
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    TopPlatformView(status: _status),
                    ConnectionStatusView(
                      status: _status,
                      onButtonClick: () async {
                        print(_logs[0].response);
                        setState(() => _status = Status.loading);
                        final log = await _repository.ping();
                        _logs.add(log);

                        await Future.delayed(
                          const Duration(milliseconds: 1250),
                        );

                        setState(
                          () => _status =
                              (200 <= log.status && log.status <= 399)
                                  ? Status.success
                                  : Status.error,
                        );
                      },
                    ),
                    GettingStartedCards()
                  ],
                ),
              ),

              // bottomsheet
              Align(
                alignment: Alignment.bottomCenter,
                child: CollapsibleBottomSheet(
                  logs: _logs,
                  projectInfo: _repository.getProjectInfo(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
