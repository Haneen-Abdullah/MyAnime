import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/api_client.dart';
import 'package:dio/dio.dart';

class AnimePage {
  final List<Anime> animes;
  final bool hasNext;
  final int count;

  const AnimePage({
    required this.animes,
    required this.hasNext,
    required this.count,
  });
}

class AnimeService {
  static const String animeFields =
      "canonicalTitle,description,averageRating,posterImage";

  static Future<AnimePage> getAllData({int offset = 0}) async {
    try {
      final response = await ApiClient.dio.get(
        "/anime",
        queryParameters: {
          "page[limit]": 20,
          "page[offset]": offset,
          "filter[status]": "upcoming",
          "fields[anime]": animeFields,
        },
      );

      final responseData = response.data;
      final data = responseData["data"] as List;
      final links = responseData["links"];
      final meta = responseData["meta"];

      final animes = data
          .map((item) => Anime.fromJson(item))
          .toList();

      return AnimePage(
        animes: animes,
        hasNext: links is Map && links["next"] != null,
        count: meta is Map ? (meta["count"] ?? 0) as int : 0,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException("Failed to read data from the server.");
    }
  }

  static Future<AnimePage> searchAnime({
    required String query,
    int page = 1,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        "/anime",
        queryParameters: {
          "filter[text]": query,
          "page[number]": page,
          "page[size]": 10,
          "fields[anime]": animeFields,
        },
      );

      final responseData = response.data;
      final data = responseData["data"] as List;
      final links = responseData["links"];
      final meta = responseData["meta"];

      final animes = data
          .map((item) => Anime.fromJson(item))
          .toList();

      return AnimePage(
        animes: animes,
        hasNext: links is Map && links["next"] != null,
        count: meta is Map ? (meta["count"] ?? 0) as int : 0,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException("Failed to read data from the server.");
    }
  }

  // Get all favourite anime using their IDs in one request
  static Future<List<Anime>> getAnimeByIds(
      List<String> ids,
      ) async {
    if (ids.isEmpty) return [];

    try {
      final response = await ApiClient.dio.get(
        "/anime",
        queryParameters: {
          "filter[id]": ids.join(","),
          "fields[anime]": animeFields,
        },
      );

      final data = response.data["data"] as List;

      return data
          .map((item) => Anime.fromJson(item))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException("Failed to read data from the server.");
    }
  }
}