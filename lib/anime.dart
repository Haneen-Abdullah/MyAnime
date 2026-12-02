class Anime {
  final String id;
  final String name;
  final String desc;
  final String image;
  final String rating;

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
  });

  factory Anime.fromJson(Map<String, dynamic> data) {
    final attributes = data["attributes"] is Map
        ? data["attributes"] as Map
        : {};
    final imageData = attributes["posterImage"];
    final imageUrl = imageData is Map
        ? imageData["original"] ?? imageData["large"] ?? imageData["medium"]
        : null;

    return Anime(
      id: data["id"]?.toString() ?? "",
      name: attributes["canonicalTitle"] ?? "Unknown title",
      desc: attributes["description"] ?? "No description",
      image: imageUrl ?? "https://placehold.co/300x450?text=No+Image",
      rating: attributes["averageRating"]?.toString() ?? "N/A",
    );
  }
}