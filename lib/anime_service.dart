import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/api_client.dart';
import 'package:dio/dio.dart';

class AnimePage {
  final List<Anime> animes;
  final bool hasNext;

  const AnimePage({
    required this.animes,
    required this.hasNext,
  });
}

class AnimeService {
  static Future<AnimePage> getAllData({int offset = 0}) async {
    try {
      final response = await ApiClient.dio.get(
        "/anime",
        queryParameters: {
          "page[limit]": 20,
          "page[offset]": offset,
          "filter[status]": "upcoming",
          "fields[anime]":
          "canonicalTitle,description,averageRating,posterImage",
        },
      );

      final responseData = response.data;
      final data = responseData["data"] as List;
      final links = responseData["links"];

      final animes = data
          .map((item) => Anime.fromJson(item))
          .toList();

      final hasNext = links is Map && links["next"] != null;

      return AnimePage(
        animes: animes,
        hasNext: hasNext,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException("Failed to read data from the server.");
    }
  }
}
