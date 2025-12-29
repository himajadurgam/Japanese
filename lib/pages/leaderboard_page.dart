import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Global Leaderboard'),
        centerTitle: true,
        backgroundColor: theme.colorScheme.surface,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('quizResults')
            .orderBy('timestamp', descending: true)
            .limit(50)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading leaderboard',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No quiz results yet!',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Complete a quiz to see scores here',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          // Convert to list and sort by score
          final List<Map<String, dynamic>> sortedData = docs
              .map((d) {
                final data = d.data() as Map<String, dynamic>;
                data['id'] = d.id; // Keep document ID
                return data;
              })
              .toList();

          // Sort by score descending (highest first)
          sortedData.sort((a, b) => 
            (b['score'] ?? 0).compareTo(a['score'] ?? 0)
          );

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sortedData.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final data = sortedData[index];
              final score = data['score'] ?? 0;
              final language = data['language'] ?? 'Unknown';
              final userName = data['userName'] ?? 'Anonymous';
              final userPhoto = data['userPhoto'] ?? '';
              final userId = data['userId'] ?? '';
              
              final isCurrentUser = userId == FirebaseAuth.instance.currentUser?.uid;
              final isTop3 = index < 3;
              final rankColors = [
                Colors.amber,
                Colors.grey[400]!,
                Colors.brown[300]!
              ];

              return Card(
                elevation: isTop3 ? 4 : 1,
                color: isCurrentUser 
                    ? theme.colorScheme.primaryContainer.withOpacity(0.3)
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: isCurrentUser
                      ? BorderSide(
                          color: theme.colorScheme.primary,
                          width: 2,
                        )
                      : BorderSide.none,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Stack(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: isTop3 
                            ? rankColors[index]
                            : theme.colorScheme.primaryContainer,
                        backgroundImage: userPhoto.isNotEmpty 
                            ? NetworkImage(userPhoto)
                            : null,
                        child: userPhoto.isEmpty
                            ? Text(
                                userName.isNotEmpty 
                                    ? userName[0].toUpperCase()
                                    : '?',
                                style: TextStyle(
                                  color: isTop3 ? Colors.white : null,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isTop3 ? rankColors[index] : Colors.grey[300],
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: isTop3 ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          userName,
                          style: TextStyle(
                            fontWeight: isCurrentUser 
                                ? FontWeight.bold 
                                : FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isCurrentUser)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'You',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(
                          language == 'japanese' 
                              ? Icons.translate 
                              : Icons.language,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          language.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: score >= 7 
                          ? Colors.green[50]
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: score >= 7 
                            ? Colors.green 
                            : theme.colorScheme.outline.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      '$score / 10',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: score >= 7 ? Colors.green : null,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}