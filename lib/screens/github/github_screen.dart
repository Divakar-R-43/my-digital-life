
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class GitHubScreen extends StatefulWidget {
  const GitHubScreen({super.key});

  @override
  State<GitHubScreen> createState() => _GitHubScreenState();
}

class _GitHubScreenState extends State<GitHubScreen> {
  static const Color primary = Color(0xFF6C63C7);
  static const Color background = Color(0xFFF7F7FB);

  final usernameController = TextEditingController();

  bool isLoading = false;
  String? errorMessage;
  Map<String, dynamic>? profile;
  List<dynamic> repositories = [];

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }

  Future<void> searchGitHub() async {
    final username = usernameController.text.trim();

    if (username.isEmpty) {
      setState(() {
        errorMessage = 'Enter a GitHub username';
        profile = null;
        repositories = [];
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      profile = null;
      repositories = [];
    });

    try {
      final profileResponse = await http.get(
        Uri.https('api.github.com', '/users/$username'),
        headers: {
          'Accept': 'application/vnd.github+json',
        },
      );

      if (profileResponse.statusCode == 404) {
        throw Exception('GitHub username not found');
      }

      if (profileResponse.statusCode == 403) {
        throw Exception('GitHub API rate limit reached. Try again later.');
      }

      if (profileResponse.statusCode != 200) {
        throw Exception('Unable to load GitHub profile');
      }

      final profileData = jsonDecode(profileResponse.body);

      final repoResponse = await http.get(
        Uri.https(
          'api.github.com',
          '/users/$username/repos',
          {
            'sort': 'updated',
            'per_page': '100',
          },
        ),
        headers: {
          'Accept': 'application/vnd.github+json',
        },
      );

      if (repoResponse.statusCode != 200) {
        throw Exception('Unable to load repositories');
      }

      final repoData = jsonDecode(repoResponse.body);

      if (!mounted) return;

      setState(() {
        profile = profileData as Map<String, dynamic>;
        repositories = repoData as List<dynamic>;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> openUrl(String? url) async {
    if (url == null || url.isEmpty) return;

    final uri = Uri.tryParse(url);

    if (uri == null || uri.scheme != 'https') return;

    try {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open link')),
      );
    }
  }

  Widget sectionTitle(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF25243A),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
        ],
      ],
    );
  }

  Widget buildProfileCard() {
    final data = profile!;
    final avatarUrl = data['avatar_url']?.toString() ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFEAE9F1)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 37,
            backgroundColor: const Color(0xFFF0EEFF),
            backgroundImage:
                avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
            child: avatarUrl.isEmpty
                ? const Icon(Icons.person, size: 32, color: primary)
                : null,
          ),
          const SizedBox(height: 10),
          Text(
            data['name']?.toString().isNotEmpty == true
                ? data['name']
                : data['login'] ?? 'GitHub User',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF25243A),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '@${data['login'] ?? ''}',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
          if (data['bio'] != null &&
              data['bio'].toString().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              data['bio'],
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Color(0xFF656477),
              ),
            ),
          ],
          const SizedBox(height: 17),
          Row(
            children: [
              Expanded(
                child: profileStat(
                  Icons.people_outline,
                  '${data['followers'] ?? 0}',
                  'Followers',
                ),
              ),
              Expanded(
                child: profileStat(
                  Icons.person_add_alt_outlined,
                  '${data['following'] ?? 0}',
                  'Following',
                ),
              ),
              Expanded(
                child: profileStat(
                  Icons.book_outlined,
                  '${data['public_repos'] ?? 0}',
                  'Repositories',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 39,
            child: OutlinedButton.icon(
              onPressed: () => openUrl(data['html_url']),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text(
                'Open GitHub Profile',
                style: TextStyle(fontSize: 12),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: const BorderSide(color: primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget profileStat(
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      children: [
        Icon(icon, color: primary, size: 19),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF25243A),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget buildRepositoryCard(Map<String, dynamic> repo) {
    final isPrivate = repo['private'] == true;
    final language = repo['language']?.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFEAE9F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.folder_outlined,
                size: 19,
                color: primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  repo['name']?.toString() ?? 'Repository',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF25243A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isPrivate
                      ? const Color(0xFFFFF1E8)
                      : const Color(0xFFEAF5F1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isPrivate ? 'Private' : 'Public',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isPrivate
                        ? Colors.orange.shade800
                        : Colors.green.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            repo['description']?.toString().isNotEmpty == true
                ? repo['description']
                : 'No description available',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              height: 1.4,
              color: Color(0xFF77768A),
            ),
          ),
          const SizedBox(height: 11),
          Wrap(
            spacing: 15,
            runSpacing: 7,
            children: [
              if (language != null)
                _repoInfo(Icons.code, language),
              _repoInfo(
                Icons.star_outline,
                '${repo['stargazers_count'] ?? 0}',
              ),
              _repoInfo(
                Icons.call_split,
                '${repo['forks_count'] ?? 0}',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => openUrl(repo['html_url']),
              icon: const Icon(Icons.open_in_new, size: 15),
              label: const Text(
                'View Repository',
                style: TextStyle(fontSize: 11),
              ),
              style: TextButton.styleFrom(
                foregroundColor: primary,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _repoInfo(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.black54),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget buildMessage({
    required IconData icon,
    required String title,
    required String subtitle,
    Color color = primary,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'GitHub Integration',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF25243A),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    sectionTitle(
                      'Explore GitHub Profile',
                      subtitle:
                          'View public profile information and repositories.',
                    ),
                    const SizedBox(height: 13),
                    TextField(
                      controller: usernameController,
                      onSubmitted: (_) {
                        if (!isLoading) searchGitHub();
                      },
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Enter GitHub username',
                        hintStyle: const TextStyle(fontSize: 12),
                        prefixIcon: const Icon(
                          Icons.person_search_outlined,
                          size: 19,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFEAE9F1),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFEAE9F1),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: primary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 40,
                      child: FilledButton.icon(
                        onPressed: isLoading ? null : searchGitHub,
                        style: FilledButton.styleFrom(
                          backgroundColor: primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        icon: const Icon(Icons.search, size: 17),
                        label: const Text(
                          'Search GitHub',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    if (isLoading) ...[
                      const SizedBox(height: 35),
                      const Center(
                        child: CircularProgressIndicator(
                          color: primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Center(
                        child: Text(
                          'Loading GitHub profile...',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                    ],
                    if (errorMessage != null) ...[
                      const SizedBox(height: 20),
                      buildMessage(
                        icon: Icons.error_outline,
                        title: 'Something went wrong',
                        subtitle: errorMessage!,
                        color: Colors.red,
                      ),
                    ],
                    if (profile != null) ...[
                      const SizedBox(height: 20),
                      sectionTitle('GitHub Profile'),
                      const SizedBox(height: 10),
                      buildProfileCard(),
                      const SizedBox(height: 20),
                      sectionTitle(
                        'Repositories',
                        subtitle:
                            '${repositories.length} repositories returned by GitHub',
                      ),
                      const SizedBox(height: 10),
                      if (repositories.isEmpty)
                        buildMessage(
                          icon: Icons.folder_off_outlined,
                          title: 'No Public Repositories',
                          subtitle:
                              'This account has no public repositories to display.',
                        )
                      else
                        ...repositories.map(
                          (repo) => buildRepositoryCard(
                            repo as Map<String, dynamic>,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
