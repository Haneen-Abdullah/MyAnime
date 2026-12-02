import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();

  final List<Anime> animes = [];

  int offset = 0;

  bool isLoading = false;
  bool hasNext = true;

  String? errorMessage;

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

  Future<void> _getData({bool refresh = false}) async {
    if (isLoading || (!hasNext && !refresh)) return;

    if (refresh) {
      offset = 0;
      hasNext = true;
      animes.clear();
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final page = await AnimeService.getAllData(
        offset: offset,
      );

      if (!mounted) return;

      setState(() {
        animes.addAll(page.animes);

        offset += page.animes.length;

        hasNext = page.hasNext;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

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
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (animes.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading)
                const CircularProgressIndicator()
              else
                Text(errorMessage ?? "No data available"),

              const SizedBox(height: 12),

              if (!isLoading)
                ElevatedButton(
                  onPressed: () => _getData(),
                  child: const Text("Retry"),
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _getData(refresh: true),
        child: GridView.builder(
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

            return AnimeCard(anime: animes[index]);
          },
        ),
      ),
    );
  }
}