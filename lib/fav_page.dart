import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/auth_service.dart';
import 'package:go_router/go_router.dart';

class FavPage extends StatefulWidget {
  const FavPage({super.key});

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  List<Anime> animes = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _getFavourites();
  }

  Future<void> _getFavourites() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final ids = AuthService.instance.getFavourites();

      if (ids.isEmpty) {
        setState(() {
          animes = [];
          isLoading = false;
        });
        return;
      }

      final result = await AnimeService.getAnimeByIds(ids);

      if (!mounted) return;

      setState(() {
        animes = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _removeFavourite(String id) async {
    await AuthService.instance.removeFavourite(id);

    if (!mounted) return;

    setState(() {
      animes.removeWhere((anime) => anime.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favourites"),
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
              onTap: () {
                Navigator.pop(context);
                context.go('/fav');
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
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(errorMessage!),
            ElevatedButton(
              onPressed: _getFavourites,
              child: const Text("Retry"),
            ),
          ],
        ),
      )
          : animes.isEmpty
          ? const Center(
        child: Text("No favourites yet"),
      )
          : RefreshIndicator(
        onRefresh: _getFavourites,
        child: GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
          ),
          itemCount: animes.length,
          itemBuilder: (context, index) {
            return AnimeCard(
              key: ValueKey(animes[index].id),
              anime: animes[index],
            );
          },
        ),
      ),
    );
  }
}