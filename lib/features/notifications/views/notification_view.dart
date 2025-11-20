import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twitter_clone/common/common.dart';
import 'package:twitter_clone/constants/constants.dart';
import 'package:twitter_clone/features/auth/controller/auth_controller.dart';
import 'package:twitter_clone/features/notifications/controller/notification_controller.dart';
import 'package:twitter_clone/features/notifications/widget/notification_tile.dart';
import 'package:twitter_clone/models/notification_model.dart' as model;
import 'package:twitter_clone/theme/pallete.dart';

class NotificationView extends ConsumerWidget {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserDetailsProvider).value;

    return Scaffold(
      appBar: AppBar(
        // REMOVED centerTitle: false (Default is usually fine, or explicit center)
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 28, // INCREASED SIZE significantly
          ),
        ),
      ),
      body: currentUser == null
          ? const Loader()
          : ref.watch(getNotificationsProvider(currentUser.uid)).when(
                data: (notifications) {
                  return ref.watch(getLatestNotificationProvider).when(
                        data: (data) {
                          if (data.events.contains(
                            'databases.*.collections.${AppwriteConstants.notificationsCollection}.documents.*.create',
                          )) {
                            final latestNotif =
                                model.Notification.fromMap(data.payload);
                            if (latestNotif.uid == currentUser.uid &&
                                !notifications
                                    .any((n) => n.id == latestNotif.id)) {
                              notifications.insert(0, latestNotif);
                            }
                          }

                          return _buildNotificationList(notifications);
                        },
                        error: (error, stackTrace) => ErrorText(
                          error: error.toString(),
                        ),
                        loading: () {
                          return _buildNotificationList(notifications);
                        },
                      );
                },
                error: (error, stackTrace) => ErrorText(
                  error: error.toString(),
                ),
                loading: () => const Loader(),
              ),
    );
  }

  Widget _buildNotificationList(List<model.Notification> notifications) {
    return ListView.separated(
      itemCount: notifications.length,
      separatorBuilder: (BuildContext context, int index) {
        return const Divider(
          color: Pallete.greyColor,
          thickness: 0.2,
          height: 0,
        );
      },
      itemBuilder: (BuildContext context, int index) {
        final notification = notifications[index];
        return NotificationTile(
          notification: notification,
        );
      },
    );
  }
}
