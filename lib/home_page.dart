import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  int _favouritesVersion = 0;
  final List<Anime> animes = [];

  Timer? _debounce;

  int offset = 0;
  int searchPage = 1;
  int _requestId = 0;

  int? searchCount;

  bool isLoading = false;
  bool hasNext = true;

  String? errorMessage;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();

    debugPrint("Home: initState");

    _getData();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels + 200 >=
          _scrollController.position.maxScrollExtent) {
        _getData();
      }
    });
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();

    final query = value.trim();

    setState(() {
      searchQuery = query;
      animes.clear();
      offset = 0;
      searchPage = 1;
      searchCount = null;
      hasNext = true;
      isLoading = false;
      errorMessage = null;
      _requestId++;
    });

    if (query.isEmpty) {
      _getData(refresh: true);
      return;
    }

    _debounce = Timer(
      const Duration(milliseconds: 500),
          () {
        if (mounted) {
          _getData(refresh: true);
        }
      },
    );
  }

  Future<void> _getData({bool refresh = false}) async {
    if (isLoading || (!hasNext && !refresh)) return;

    if (refresh) {
      animes.clear();
      offset = 0;
      searchPage = 1;
      hasNext = true;
      searchCount = null;
    }

    final requestId = ++_requestId;
    final query = searchQuery;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final page = query.isEmpty
          ? await AnimeService.getAllData(offset: offset)
          : await AnimeService.searchAnime(
        query: query,
        page: searchPage,
      );

      if (!mounted || requestId != _requestId) return;

      setState(() {
        animes.addAll(page.animes);

        hasNext = page.hasNext;
        searchCount = page.count;

        if (query.isEmpty) {
          offset += page.animes.length;
        } else {
          searchPage++;
        }
      });
    } on ApiException catch (e) {
      if (!mounted || requestId != _requestId) return;

      if (animes.isEmpty) {
        setState(() {
          errorMessage = e.message;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            action: SnackBarAction(
              label: "Retry",
              onPressed: () => _getData(),
            ),
          ),
        );
      }
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildEmptyState() {
    String message;

    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (searchQuery.isNotEmpty && searchCount == 0) {
      message = 'No results for "$searchQuery"';
    } else {
      message = errorMessage ?? "No data available";
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 100),
        Center(
          child: Column(
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _getData(refresh: true),
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("MyAnime"),
        actions: [
          IconButton(
            onPressed: () => AuthService.instance.logout(),
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
          ),
        ],
      ),

      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Text(
                "MyAnime",
                style: TextStyle(fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Home"),
              onTap: () {
                Navigator.pop(context);
                context.go('/home');
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text("Favourites"),
              onTap: () async {
                Navigator.pop(context);

                await context.push('/fav');

                if (!mounted) return;

                setState(() {
                  _favouritesVersion++;
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: () {
                AuthService.instance.logout();
              },
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: "Search anime...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                  icon: const Icon(Icons.clear),
                )
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _getData(refresh: true),
              child: animes.isEmpty
                  ? _buildEmptyState()
                  : GridView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                ),
                itemCount: animes.length + (isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= animes.length) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  return AnimeCard(
                    key: ValueKey('${animes[index].id}-$_favouritesVersion'),
                    anime: animes[index],
                  );

                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}