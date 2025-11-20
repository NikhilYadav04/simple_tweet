import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twitter_clone/common/error_page.dart';
import 'package:twitter_clone/common/loading_page.dart';
import 'package:twitter_clone/features/explore/controller/explore_controller.dart';
import 'package:twitter_clone/features/explore/widgets/search_tile.dart';
import 'package:twitter_clone/theme/pallete.dart';

class ExploreView extends ConsumerStatefulWidget {
  const ExploreView({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ExploreViewState();
}

class _ExploreViewState extends ConsumerState<ExploreView> {
  final searchController = TextEditingController();
  bool isShowUsers = false;

  @override
  void dispose() {
    super.dispose();
    searchController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 65,
        title: Container(
          height: 42,
          decoration: BoxDecoration(
            color: Pallete.searchBarColor,
            borderRadius: BorderRadius.circular(30),
          ),
          child: TextField(
            controller: searchController,
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                setState(() {
                  isShowUsers = true;
                });
              }
            },
            style: const TextStyle(fontSize: 15),
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              border: InputBorder.none,
              hintText: 'Search Twitter',
              hintStyle: TextStyle(
                color: Pallete.greyColor.withOpacity(0.5),
                fontSize: 15,
              ),
              prefixIcon: Icon(
                Icons.search,
                color: Pallete.greyColor.withOpacity(0.5),
                size: 20,
              ),
              suffixIcon: isShowUsers && searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.close,
                        color: Pallete.greyColor,
                        size: 20,
                      ),
                      onPressed: () {
                        searchController.clear();
                        setState(() {
                          isShowUsers = false;
                        });
                      },
                    )
                  : null,
            ),
          ),
        ),
      ),
      body: isShowUsers
          ? ref.watch(searchUserProvider(searchController.text)).when(
                data: (users) {
                  return users.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.person_search,
                                size: 70,
                                color: Pallete.greyColor.withOpacity(0.3),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No results for "${searchController.text}"',
                                style: TextStyle(
                                  color: Pallete.greyColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Try searching for something else',
                                style: TextStyle(
                                  color: Pallete.greyColor.withOpacity(0.7),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: users.length,
                          padding: const EdgeInsets.only(top: 4),
                          itemBuilder: (BuildContext context, int index) {
                            final user = users[index];
                            return SearchTile(userModel: user);
                          },
                        );
                },
                error: (error, st) => ErrorText(
                  error: error.toString(),
                ),
                loading: () => const Loader(),
              )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Pallete.blueColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.search,
                      size: 50,
                      color: Pallete.blueColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Search for people',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Find friends and interesting accounts',
                    style: TextStyle(
                      color: Pallete.greyColor,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
