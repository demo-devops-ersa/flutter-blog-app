import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080',
);

void main() {
  runApp(const BlogApp());
}

class BlogApp extends StatelessWidget {
  const BlogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blog Demo',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const PostListScreen(),
    );
  }
}

class Post {
  final int id;
  final String title;
  final String content;
  final String author;

  Post({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
  });

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: json['id'] as int,
        title: json['title'] as String,
        content: json['content'] as String,
        author: json['author'] as String? ?? 'Anonymous',
      );
}

class PostListScreen extends StatefulWidget {
  const PostListScreen({super.key});

  @override
  State<PostListScreen> createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  late Future<List<Post>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _postsFuture = _fetchPosts();
  }

  Future<List<Post>> _fetchPosts() async {
    final res = await http.get(Uri.parse('$apiBaseUrl/api/posts'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load posts (${res.statusCode})');
    }
    final List<dynamic> data = jsonDecode(res.body) as List<dynamic>;
    return data.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Blog Demo')),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _postsFuture = _fetchPosts();
          });
        },
        child: FutureBuilder<List<Post>>(
          future: _postsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            final posts = snapshot.data ?? [];
            if (posts.isEmpty) {
              return const Center(child: Text('No posts yet.'));
            }
            return ListView.separated(
              itemCount: posts.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final post = posts[i];
                return ListTile(
                  title: Text(post.title),
                  subtitle: Text('By ${post.author}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PostDetailScreen(postId: post.id),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class PostDetailScreen extends StatefulWidget {
  final int postId;
  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _commentController = TextEditingController();
  late Future<Map<String, dynamic>> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = _fetchDetail();
  }

  Future<Map<String, dynamic>> _fetchDetail() async {
    final res = await http.get(Uri.parse('$apiBaseUrl/api/posts/${widget.postId}'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load post (${res.statusCode})');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> _submitComment() async {
    final body = _commentController.text.trim();
    if (body.isEmpty) return;
    final res = await http.post(
      Uri.parse('$apiBaseUrl/api/posts/${widget.postId}/comments'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'author': 'Mobile User', 'body': body}),
    );
    if (res.statusCode == 201) {
      _commentController.clear();
      setState(() {
        _detailFuture = _fetchDetail();
      });
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Article Detail')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final data = snapshot.data!;
          final post = data['post'] as Map<String, dynamic>;
          final views = data['views'] ?? 0;
          final comments = (data['comments'] as List<dynamic>? ?? []);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(post['title'] as String, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text('By ${post['author']} • $views views',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 16),
              Text(post['content'] as String),
              const Divider(height: 32),
              Text('Comments (${comments.length})',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: const InputDecoration(
                        hintText: 'Write a comment...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(onPressed: _submitComment, child: const Text('Send')),
                ],
              ),
              const SizedBox(height: 12),
              ...comments.map((c) {
                final item = c as Map<String, dynamic>;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item['author'] as String? ?? 'Guest'),
                  subtitle: Text(item['body'] as String? ?? ''),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
