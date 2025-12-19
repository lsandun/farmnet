import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_urls.dart';
import '../../data/buyer_repository.dart';
import '../../data/models/review_model.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';

final farmerReviewsProvider = FutureProvider.family<FarmerReviewsResponse, int>((ref, farmerId) async {
  return ref.read(buyerRepositoryProvider).getFarmerReviews(farmerId);
});

class FarmerProfileScreen extends ConsumerWidget {
  final int farmerId;
  final String farmerName;
  final String? profileImage;

  const FarmerProfileScreen({
    super.key,
    required this.farmerId,
    required this.farmerName,
    this.profileImage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(farmerReviewsProvider(farmerId));
    final authState = ref.watch(authProvider);
    final isMyProfile = authState.user != null && authState.user!.id == farmerId.toString();

    // Construct image URL
    String? imageUrl = profileImage;
    if (imageUrl != null && !imageUrl.startsWith('http')) {
      imageUrl = '${AppUrls.baseUrl.replaceAll('/api', '')}/storage/$imageUrl';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Farmer Profile')),
      body: reviewsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (data) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Profile
                Container(
                  color: Colors.green[50],
                  padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.green,
                        backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
                        child: imageUrl == null ? const Icon(Icons.person, size: 60, color: Colors.white) : null,
                      ),
                      const SizedBox(height: 16),
                      Text(farmerName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                         mainAxisAlignment: MainAxisAlignment.center,
                         children: [
                           Text(
                             data.averageRating.toString(), 
                             style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.amber)
                           ),
                           const SizedBox(width: 8),
                           RatingBarIndicator(
                             rating: data.averageRating,
                             itemBuilder: (context, index) => const Icon(
                               Icons.star,
                               color: Colors.amber,
                             ),
                             itemCount: 5,
                             itemSize: 24.0,
                             direction: Axis.horizontal,
                           ),
                         ],
                      ),
                      Text(
                        'Based on ${data.totalReviews} reviews',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Reviews', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),

                if (data.reviews.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(child: Text('No reviews yet', style: TextStyle(color: Colors.grey))),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: data.reviews.length,
                    itemBuilder: (context, index) {
                      final review = data.reviews[index];
                      final reviewerName = review.reviewer?['name'] ?? 'Buyer';
                      final date = DateTime.tryParse(review.createdAt);
                      final formattedDate = date != null ? DateFormat('MMM dd, yyyy').format(date) : '';

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(reviewerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text(formattedDate, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              RatingBarIndicator(
                                rating: review.rating.toDouble(),
                                itemBuilder: (context, index) => const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                ),
                                itemCount: 5,
                                itemSize: 16.0,
                                direction: Axis.horizontal,
                              ),
                              const SizedBox(height: 8),
                              if (review.comment != null && review.comment!.isNotEmpty)
                                Text(review.comment!),
                              
                              // Display Images
                              if (review.images.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: SizedBox(
                                    height: 100,
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: review.images.length,
                                      itemBuilder: (context, imgIndex) {
                                         final imgPath = review.images[imgIndex];
                                         return Padding(
                                           padding: const EdgeInsets.only(right: 8.0),
                                           child: ClipRRect(
                                             borderRadius: BorderRadius.circular(8),
                                             child: Image.network(
                                               '${AppUrls.baseUrl.replaceAll('/api', '')}/storage/$imgPath',
                                               width: 100, height: 100, fit: BoxFit.cover,
                                               errorBuilder: (_, __, ___) => Container(color: Colors.grey[300], width: 100, height: 100, child: const Icon(Icons.error)),
                                             ),
                                           ),
                                         );
                                      },
                                    ),
                                  ),
                                ),

                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _ReviewLikeButton(review: review),
                                  
                                  // Reply Button for Farmer
                                  if (isMyProfile && review.replyComment == null)
                                    TextButton(
                                      onPressed: () => _showReplyDialog(context, ref, review.id, farmerId),
                                      child: const Text('Reply'),
                                    )
                                ],
                              ),

                              // Farmer Reply
                              if (review.replyComment != null)
                                Container(
                                  margin: const EdgeInsets.only(top: 12),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border(left: BorderSide(color: Colors.green[800]!, width: 4))
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Response from Farmer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green[800])),
                                      const SizedBox(height: 4),
                                      Text(review.replyComment!, style: const TextStyle(fontSize: 14)),
                                      if (review.replyDate != null)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            DateFormat('MMM dd, yyyy').format(DateTime.parse(review.replyDate!)),
                                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showReplyDialog(BuildContext context, WidgetRef ref, int reviewId, int farmerId) {
    final TextEditingController replyController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reply to Review'),
          content: TextField(
            controller: replyController,
            decoration: const InputDecoration(hintText: 'Enter your reply'),
            maxLines: 3,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (replyController.text.trim().isNotEmpty) {
                  try {
                    await ref.read(buyerRepositoryProvider).replyToReview(reviewId, replyController.text.trim());
                    Navigator.pop(context);
                    ref.refresh(farmerReviewsProvider(farmerId)); // Refresh list
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reply posted!'), backgroundColor: Colors.green));
                  } catch (e) {
                     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red));
                  }
                }
              },
              child: const Text('Post Reply'),
            ),
          ],
        );
      },
    );
  }
}

class _ReviewLikeButton extends ConsumerStatefulWidget {
  final Review review;
  const _ReviewLikeButton({required this.review});

  @override
  ConsumerState<_ReviewLikeButton> createState() => _ReviewLikeButtonState();
}

class _ReviewLikeButtonState extends ConsumerState<_ReviewLikeButton> {
  late bool _isLiked;
  late int _count;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.review.isLikedByMe;
    _count = widget.review.likesCount;
  }
  
  @override
  void didUpdateWidget(_ReviewLikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.review.isLikedByMe != widget.review.isLikedByMe || 
        oldWidget.review.likesCount != widget.review.likesCount) {
       _isLiked = widget.review.isLikedByMe;
       _count = widget.review.likesCount;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: _isLoading ? null : () async {
         setState(() {
           _isLoading = true;
           // Optimistic Update
           _isLiked = !_isLiked;
           _count += _isLiked ? 1 : -1;
         });
         
         try {
           final result = await ref.read(buyerRepositoryProvider).toggleLike(widget.review.id);
           if (mounted) {
             setState(() {
               _isLoading = false;
               _count = result['likes_count'];
               _isLiked = result['is_liked'];
             });
           }
         } catch (e) {
           if (mounted) {
             // Revert
             setState(() {
               _isLoading = false;
               _isLiked = !_isLiked;
               _count += _isLiked ? 1 : -1;
             });
             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Connection failed'), backgroundColor: Colors.red));
           }
         }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        decoration: BoxDecoration(
          color: _isLiked ? Colors.blue.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _isLiked ? Colors.blue : Colors.grey[300]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
              size: 16,
              color: _isLiked ? Colors.blue : Colors.grey[600],
            ),
            const SizedBox(width: 6),
            Text(
              _count > 0 ? '$_count' : 'Helpful',
              style: TextStyle(
                color: _isLiked ? Colors.blue : Colors.grey[600],
                fontSize: 12,
                fontWeight: FontWeight.bold
              ),
            ),
          ],
        ),
      ),
    );
  }
}
