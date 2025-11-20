import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:twitter_clone/common/error_page.dart';
import 'package:twitter_clone/common/loading_page.dart';
import 'package:twitter_clone/constants/constants.dart';
import 'package:twitter_clone/features/auth/controller/auth_controller.dart';
import 'package:twitter_clone/features/tweet/widgets/tweet_card.dart';
import 'package:twitter_clone/features/user_profile/controller/user_profile_controller.dart';
import 'package:twitter_clone/features/user_profile/view/edit_profile_view.dart';
import 'package:twitter_clone/features/user_profile/widget/follow_count.dart';
import 'package:twitter_clone/models/user_model.dart';
import 'package:twitter_clone/theme/pallete.dart';

class UserProfile extends ConsumerWidget {
  final UserModel user;
  const UserProfile({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserDetailsProvider).value;

    return currentUser == null
        ? const Loader()
        : SafeArea(
          child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverAppBar(
                    expandedHeight: 190,
                    floating: true,
                    snap: true,
                    flexibleSpace: Stack(
                      children: [
                        Positioned.fill(
                          child: user.bannerPic.isEmpty
                              ? Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Pallete.blueColor,
                                        Pallete.blueColor.withOpacity(0.7),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                )
                              : Image.network(
                                  user.bannerPic,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        Positioned(
                          bottom: 0,
                          left: 16,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.black,
                                width: 4,
                              ),
                            ),
                            child: CircleAvatar(
                              backgroundImage: NetworkImage(user.profilePic),
                              radius: 45,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          right: 16,
                          child: OutlinedButton(
                            onPressed: () {
                              if (currentUser.uid == user.uid) {
                                Navigator.push(context, EditProfileView.route());
                              } else {
                                ref
                                    .read(userProfileControllerProvider.notifier)
                                    .followUser(
                                      user: user,
                                      context: context,
                                      currentUser: currentUser,
                                    );
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: currentUser.uid == user.uid
                                  ? Colors.transparent
                                  : currentUser.following.contains(user.uid)
                                      ? Pallete.whiteColor
                                      : Pallete.blueColor,
                              foregroundColor: currentUser.uid == user.uid
                                  ? Pallete.whiteColor
                                  : currentUser.following.contains(user.uid)
                                      ? Colors.black
                                      : Pallete.whiteColor,
                              side: BorderSide(
                                color: currentUser.uid == user.uid
                                    ? Pallete.greyColor
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 8,
                              ),
                            ),
                            child: Text(
                              currentUser.uid == user.uid
                                  ? 'Edit Profile'
                                  : currentUser.following.contains(user.uid)
                                      ? 'Unfollow'
                                      : 'Follow',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate(
                        [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  user.name,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (user.isTwitterBlue)
                                Padding(
                                  padding: const EdgeInsets.only(left: 4.0),
                                  child: SvgPicture.asset(
                                    AssetsConstants.verifiedIcon,
                                    width: 20,
                                    height: 20,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '@${user.name}',
                            style: TextStyle(
                              fontSize: 15,
                              color: Pallete.greyColor.withOpacity(0.8),
                            ),
                          ),
                          if (user.bio.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              user.bio,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.4,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              FollowCount(
                                count: user.following.length,
                                text: 'Following',
                              ),
                              const SizedBox(width: 12),
                              FollowCount(
                                count: user.followers.length,
                                text: 'Followers',
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Divider(
                            color: Pallete.greyColor.withOpacity(0.2),
                            thickness: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                ];
              },
              body: ref.watch(getUserTweetsProvider(user.uid)).when(
                    data: (tweets) {
                      return tweets.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.post_add_outlined,
                                      size: 64,
                                      color: Pallete.greyColor.withOpacity(0.5),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No tweets yet',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Pallete.greyColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: tweets.length,
                              itemBuilder: (BuildContext context, int index) {
                                final tweet = tweets[index];
                                return TweetCard(tweet: tweet);
                              },
                            );
                    },
                    error: (error, st) => ErrorText(
                      error: error.toString(),
                    ),
                    loading: () => const Loader(),
                  ),
            ),
        );
  }
}
