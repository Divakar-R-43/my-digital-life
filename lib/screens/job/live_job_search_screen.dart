
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'saved_jobs_screen.dart';

class LiveJobSearchScreen extends StatefulWidget {
  const LiveJobSearchScreen({super.key});

  @override
  State<LiveJobSearchScreen> createState() =>
      _LiveJobSearchScreenState();
}

class _LiveJobSearchScreenState extends State<LiveJobSearchScreen> {
  final TextEditingController searchController = TextEditingController();

  final String apiUrl =
      'https://mcp.youth4work.com/api/v1/public/tools/search_jobs';

  final Color primary = const Color(0xFF6750A4);
  final Color background = const Color(0xFFF7F7FB);

  String selectedCity = 'All India';
  String selectedType = 'All Types';

  bool isLoading = false;
  String? errorMessage;

  List<Map<String, dynamic>> jobs = [];

  bool hasSearched = false;
  int currentPage = 1;
  bool hasMore = false;

  final List<String> cities = [
    'All India',
    'Chennai',
    'Bangalore',
    'Hyderabad',
    'Mumbai',
    'Pune',
    'Delhi',
    'Kolkata',
    'Coimbatore',
    'Kochi',
    'Noida',
    'Gurgaon',
  ];

  final Map<String, String> jobTypes = {
    'All Types': '',
    'Full Time': 'full-time',
    'Part Time': 'part-time',
    'Internship': 'internship',
    'Work From Home': 'work-from-home',
  };

  CollectionReference<Map<String, dynamic>> get savedJobs {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('saved_jobs');
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> searchJobs({bool loadMore = false}) async {
    if (isLoading) return;

    if (!loadMore) {
      currentPage = 1;
      jobs = [];
      errorMessage = null;
      hasSearched = true;
    } else {
      currentPage++;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final Map<String, dynamic> requestBody = {
        'query': searchController.text.trim(),
        'page': currentPage,
      };

      if (selectedCity != 'All India') {
        requestBody['city'] = selectedCity;
      }

      final type = jobTypes[selectedType] ?? '';

      if (type.isNotEmpty) {
        requestBody['type'] = type;
      }

      final response = await http
          .post(
            Uri.parse(apiUrl),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 25));

      if (response.statusCode != 200) {
        throw Exception(
          'Job service returned HTTP ${response.statusCode}.',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map) {
        throw Exception('Unexpected API response.');
      }

      final dynamic results = decoded['results'];
      final List<Map<String, dynamic>> fetchedJobs = [];

      if (results is List) {
        for (final item in results) {
          if (item is Map) {
            fetchedJobs.add(Map<String, dynamic>.from(item));
          }
        }
      }

      if (!mounted) return;

      setState(() {
        if (loadMore) {
          jobs.addAll(fetchedJobs);
        } else {
          jobs = fetchedJobs;
        }

        hasMore = decoded['hasMore'] == true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  String valueOf(
    dynamic value, {
    String fallback = 'Not specified',
  }) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  Widget verificationBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.info_outline,
            size: 12,
            color: Colors.orange.shade800,
          ),
          const SizedBox(width: 4),
          Text(
            'Unverified Listing',
            style: TextStyle(
              color: Colors.orange.shade900,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> toggleSavedJob(
    Map<String, dynamic> job,
    String url,
    String? existingDocumentId,
  ) async {
    try {
      if (existingDocumentId != null) {
        await savedJobs.doc(existingDocumentId).delete();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Job removed from Saved Jobs'),
          ),
        );
      } else {
        await savedJobs.add({
          'title': valueOf(job['title']),
          'company': valueOf(job['company']),
          'city': valueOf(job['city']),
          'type': valueOf(job['type']),
          'experience': valueOf(job['experienceYears']),
          'salary': valueOf(
            job['salaryLakhsPerYear'],
            fallback: '',
          ),
          'skills': valueOf(job['skills'], fallback: ''),
          'posted': valueOf(job['posted'], fallback: ''),
          'url': url,
          'savedAt': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Job saved successfully!'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update saved job: $e'),
        ),
      );
    }
  }

  Widget saveJobButton(Map<String, dynamic> job) {
    final url = job['url']?.toString() ?? '';

    if (url.isEmpty) {
      return const Tooltip(
        message: 'Save unavailable: job link missing',
        child: Icon(Icons.bookmark_border),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: savedJobs
          .where('url', isEqualTo: url)
          .limit(1)
          .snapshots(),
      builder: (context, snapshot) {
        final savedDocument = snapshot.data?.docs.isNotEmpty == true
            ? snapshot.data!.docs.first
            : null;

        final isSaved = savedDocument != null;

        return OutlinedButton(
          onPressed: snapshot.connectionState == ConnectionState.waiting
              ? null
              : () => toggleSavedJob(
                    job,
                    url,
                    savedDocument?.id,
                  ),
          style: OutlinedButton.styleFrom(
            foregroundColor: primary,
            side: BorderSide(color: primary.withValues(alpha: 0.4)),
            padding: const EdgeInsets.symmetric(horizontal: 11),
            minimumSize: const Size(0, 39),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_border,
                size: 16,
              ),
              const SizedBox(width: 5),
              Text(
                isSaved ? 'Saved' : 'Save',
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> openJob(String? url) async {
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Job application link is unavailable.'),
        ),
      );
      return;
    }

    final uri = Uri.tryParse(url);

    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid job application link.'),
        ),
      );
      return;
    }

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open job application page.'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open the job link.'),
        ),
      );
    }
  }

  Widget infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F0F8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: primary),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildJobCard(Map<String, dynamic> job) {
    final title = valueOf(job['title']);
    final company = valueOf(job['company']);
    final city = valueOf(job['city']);
    final type = valueOf(job['type']);
    final experience = valueOf(job['experienceYears']);

    final salary = valueOf(
      job['salaryLakhsPerYear'],
      fallback: '',
    );

    final skills = valueOf(job['skills'], fallback: '');
    final posted = valueOf(job['posted'], fallback: '');
    final jobUrl = job['url']?.toString();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFEAE8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              verificationBadge(),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.business_outlined,
                size: 15,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  company,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              infoChip(Icons.location_on_outlined, city),
              infoChip(Icons.work_outline, type),
              infoChip(Icons.school_outlined, experience),
            ],
          ),
          if (salary.isNotEmpty) ...[
            const SizedBox(height: 11),
            Text(
              'Salary: ₹$salary Lakhs / year',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.green,
              ),
            ),
          ],
          if (skills.isNotEmpty) ...[
            const SizedBox(height: 9),
            Text(
              'Skills: $skills',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.black87,
              ),
            ),
          ],
          if (posted.isNotEmpty) ...[
            const SizedBox(height: 7),
            Text(
              'Posted: $posted',
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
          ],
          const SizedBox(height: 13),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: () => openJob(jobUrl),
                icon: const Icon(Icons.open_in_new, size: 15),
                label: const Text(
                  'View & Apply',
                  style: TextStyle(fontSize: 11),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 39),
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                ),
              ),
              saveJobButton(job),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildSearchFilters() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFEAE8F0)),
      ),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => searchJobs(),
            style: const TextStyle(fontSize: 12),
            decoration: InputDecoration(
              hintText: 'Software Developer, Python...',
              hintStyle: const TextStyle(fontSize: 12),
              prefixIcon: const Icon(Icons.search, size: 19),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: selectedCity,
            isExpanded: true,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
            ),
            decoration: InputDecoration(
              labelText: 'Indian City',
              labelStyle: const TextStyle(fontSize: 12),
              prefixIcon: const Icon(
                Icons.location_on_outlined,
                size: 18,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            items: cities.map((city) {
              return DropdownMenuItem(
                value: city,
                child: Text(city),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => selectedCity = value);
              }
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: selectedType,
            isExpanded: true,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
            ),
            decoration: InputDecoration(
              labelText: 'Job Type',
              labelStyle: const TextStyle(fontSize: 12),
              prefixIcon: const Icon(Icons.work_outline, size: 18),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            items: jobTypes.keys.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(type),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => selectedType = value);
              }
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : () => searchJobs(),
              icon: const Icon(Icons.search, size: 17),
              label: const Text(
                'Search India Jobs',
                style: TextStyle(fontSize: 12),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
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

  Widget buildResults() {
    if (isLoading && jobs.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(35),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null && jobs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.error_outline,
              size: 35,
              color: Colors.red,
            ),
            const SizedBox(height: 10),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => searchJobs(),
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (hasSearched && jobs.isEmpty && !isLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'No jobs found. Try another keyword or city.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12),
        ),
      );
    }

    if (jobs.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'Search for a job to see available Indian opportunities.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${jobs.length} job(s) found',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...jobs.map(buildJobCard),
        if (isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(15),
              child: CircularProgressIndicator(),
            ),
          ),
        if (hasMore && !isLoading)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => searchJobs(loadMore: true),
              child: const Text(
                'Load More Jobs',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        if (errorMessage != null)
          Text(
            errorMessage!,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 11,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'India Job Search',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Saved Jobs',
            icon: Icon(Icons.bookmarks_outlined, color: primary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SavedJobsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Find Your Next Opportunity',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Search public job listings across India.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 18),
                buildSearchFilters(),
                const SizedBox(height: 23),
                const Text(
                  'Job Opportunities',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                buildResults(),
                const SizedBox(height: 18),
                const Text(
                  'Listings are provided by Youth4work. '
                  'Unverified means the company and vacancy '
                  'have not been independently confirmed. '
                  'Check the official company website before applying.',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
