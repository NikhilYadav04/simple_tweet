import 'package:any_link_preview/any_link_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:like_button/like_button.dart';
import 'package:twitter_clone/common/common.dart';
import 'package:twitter_clone/constants/assets_constants.dart';
import 'package:twitter_clone/core/enums/tweet_type_enum.dart';
import 'package:twitter_clone/features/auth/controller/auth_controller.dart';
import 'package:twitter_clone/features/tweet/controller/tweet_controller.dart';
import 'package:twitter_clone/features/tweet/views/twitter_reply_view.dart';
import 'package:twitter_clone/features/tweet/widgets/carousel_image.dart';
import 'package:twitter_clone/features/tweet/widgets/hashtag_text.dart';
import 'package:twitter_clone/features/tweet/widgets/tweet_icon_button.dart';
import 'package:twitter_clone/features/user_profile/view/user_profile_view.dart';
import 'package:twitter_clone/models/tweet_model.dart';
import 'package:twitter_clone/theme/pallete.dart';
import 'package:timeago/timeago.dart' as timeago;

class TweetCard extends ConsumerWidget {
  final Tweet tweet;
  const TweetCard({super.key, required this.tweet});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserDetailsProvider).value;

    return currentUser == null
        ? const SizedBox()
        : ref.watch(userDetailsProvider(tweet.uid)).when(
              data: (user) {
                return GestureDetector(
                  onTap: () =>
                      Navigator.push(context, TwitterReplyScreen.route(tweet)),
                  child: Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom:
                            BorderSide(color: Pallete.greyColor, width: 0.3),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (tweet.retweetedBy.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 42, bottom: 8),
                            child: Row(
                              children: [
                                SvgPicture.asset(AssetsConstants.retweetIcon,
                                    color: Pallete.greyColor, height: 14),
                                const SizedBox(width: 8),
                                Text(
                                  '${tweet.retweetedBy} retweeted',
                                  style: const TextStyle(
                                      color: Pallete.greyColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.push(
                                  context, UserProfileView.route(user)),
                              child: CircleAvatar(
                                backgroundImage: NetworkImage(user.profilePic),
                                radius: 24,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          user.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: Pallete.whiteColor),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (user.isTwitterBlue)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(left: 4),
                                          child: SvgPicture.asset(
                                              AssetsConstants.verifiedIcon,
                                              height: 14),
                                        ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          '@${user.name} · ${timeago.format(tweet.tweetedAt, locale: 'en_short')}',
                                          style: const TextStyle(
                                              color: Pallete.greyColor,
                                              fontSize: 15),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (tweet.repliedTo.isNotEmpty)
                                    _buildReplyText(ref, tweet.repliedTo),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        top: 4, bottom: 8),
                                    child: HashtagText(text: tweet.text),
                                  ),
                                  if (tweet.tweetType == TweetType.image)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          top: 6, bottom: 6),
                                      child: Container(
                                        height: 250,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: Pallete.greyColor
                                                .withOpacity(0.3),
                                            width: 0.5,
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          child: CarouselImage(
                                              imageLinks: tweet.imageLinks),
                                        ),
                                      ),
                                    ),
                                  if (tweet.link.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          top: 6, bottom: 6),
                                      child: AnyLinkPreview(
                                        displayDirection:
                                            UIDirection.uiDirectionHorizontal,
                                        link: 'https://${tweet.link}',
                                        borderRadius: 12,
                                        backgroundColor: Colors.black26,
                                        titleStyle: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold),
                                        bodyStyle: const TextStyle(
                                            color: Colors.grey, fontSize: 12),
                                      ),
                                    ),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        top: 8, right: 10),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        TweetIconButton(
                                            pathName:
                                                AssetsConstants.commentIcon,
                                            text: tweet.commentIds.length
                                                .toString(),
                                            onTap: () {}),
                                        TweetIconButton(
                                            pathName:
                                                AssetsConstants.retweetIcon,
                                            text: tweet.reshareCount.toString(),
                                            onTap: () {
                                              ref
                                                  .read(tweetControllerProvider
                                                      .notifier)
                                                  .reshareTweet(tweet,
                                                      currentUser, context);
                                            }),
                                        LikeButton(
                                          size: 22,
                                          isLiked: tweet.likes
                                              .contains(currentUser.uid),
                                          onTap: (isLiked) async {
                                            ref
                                                .read(tweetControllerProvider
                                                    .notifier)
                                                .likeTweet(tweet, currentUser);
                                            return !isLiked;
                                          },
                                          likeBuilder: (isLiked) {
                                            return isLiked
                                                ? SvgPicture.asset(
                                                    AssetsConstants
                                                        .likeFilledIcon,
                                                    color: Pallete.redColor)
                                                : SvgPicture.asset(
                                                    AssetsConstants
                                                        .likeOutlinedIcon,
                                                    color: Pallete.greyColor);
                                          },
                                          likeCount: tweet.likes.length,
                                          countBuilder:
                                              (likeCount, isLiked, text) {
                                            return Padding(
                                                padding: const EdgeInsets.only(
                                                    left: 2.0),
                                                child: Text(text,
                                                    style: TextStyle(
                                                        color: isLiked
                                                            ? Pallete.redColor
                                                            : Pallete.greyColor,
                                                        fontSize: 14)));
                                          },
                                        ),
                                        TweetIconButton(
                                            pathName: AssetsConstants.viewsIcon,
                                            text: (tweet.commentIds.length +
                                                    tweet.reshareCount +
                                                    tweet.likes.length)
                                                .toString(),
                                            onTap: () {}),
                                        IconButton(
                                          onPressed: () {},
                                          icon: const Icon(Icons.share_outlined,
                                              size: 18,
                                              color: Pallete.greyColor),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
              error: (error, stackTrace) => ErrorText(error: error.toString()),
              loading: () => const Loader(),
            );
  }

  Widget _buildReplyText(WidgetRef ref, String repliedToId) {
    return ref.watch(getTweetByIdProvider(repliedToId)).when(
          data: (repliedToTweet) {
            final replyingToUser =
                ref.watch(userDetailsProvider(repliedToTweet.uid)).value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: RichText(
                text: TextSpan(
                  text: 'Replying to',
                  style:
                      const TextStyle(color: Pallete.greyColor, fontSize: 14),
                  children: [
                    TextSpan(
                      text: ' @${replyingToUser?.name}',
                      style: const TextStyle(
                          color: Pallete.blueColor, fontSize: 14),
                    ),
                  ],
                ),
              ),
            );
          },
          error: (_, __) => const SizedBox(),
          loading: () => const SizedBox(),
        );
  }
}
