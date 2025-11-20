class BlogPost {
  final int id;
  final String title;
  final String description;
  final String imageUrl;

  const BlogPost({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
  });

  factory BlogPost.fromJson(Map<String, dynamic> json) {
    return BlogPost(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      imageUrl: json['image_url'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image_url': imageUrl,
    };
  }
}

/// Provides a consistent mock payload that mirrors the Swagger spec.
class BlogPostSamples {
  BlogPostSamples._();

  static List<Map<String, dynamic>> get fakeResponse => [
        {
          'id': 1,
          'title': 'Unlocking the Secrets of Flutter Development',
          'description': 'An insightful post on Flutter best practices.',
          'image_url': 'https://example.com/images/flutter_blog.png',
        },
        {
          'id': 2,
          'title': 'Provider Patterns That Scale',
          'description': 'A walkthrough of lightweight app state setups.',
          'image_url': 'https://example.com/images/provider_patterns.png',
        },
      ];
}
