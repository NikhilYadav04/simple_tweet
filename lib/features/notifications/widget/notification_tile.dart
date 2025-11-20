import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:twitter_clone/constants/constants.dart';
import 'package:twitter_clone/core/enums/notification_type_enum.dart';
import 'package:twitter_clone/models/notification_model.dart' as model;
import 'package:twitter_clone/theme/pallete.dart';

class NotificationTile extends StatelessWidget {
  final model.Notification notification;
  const NotificationTile({
    super.key,
    required this.notification,
  });

  @override
  Widget build(BuildContext context) {
    Widget leadingIcon() {
      switch (notification.notificationType) {
        case NotificationType.follow:
          return const Icon(
            Icons.person,
            color: Pallete.blueColor,
            size: 32,
          );
        case NotificationType.like:
          return SvgPicture.asset(
            AssetsConstants.likeFilledIcon,
            colorFilter: const ColorFilter.mode(
              Pallete.redColor,
              BlendMode.srcIn,
            ),
            height: 28,
          );
        case NotificationType.retweet:
          return SvgPicture.asset(
            AssetsConstants.retweetIcon,
            colorFilter: const ColorFilter.mode(
              Pallete.greenColor,
              BlendMode.srcIn,
            ),
            height: 30,
          );
        default:
          return const SizedBox();
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            child: Align(
              alignment: Alignment.topRight,
              child: leadingIcon(),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 16,
                      color: Pallete.whiteColor,
                      height: 1.3,
                    ),
                    children: [
                      TextSpan(
                        text: notification.text.split(' ').first,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      TextSpan(
                        text:
                            ' ${notification.text.split(' ').skip(1).join(' ')}',
                        style: const TextStyle(
                          color: Pallete.greyColor,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
