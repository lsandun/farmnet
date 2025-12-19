import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../buyer/data/buyer_repository.dart'; // Reuse repository
import '../../../buyer/data/models/review_model.dart';
import '../../../../core/constants/app_urls.dart';

final myReviewsProvider = FutureProvider.autoDispose<FarmerReviewsResponse>((ref) async {
  final user = ref.read(authProvider).user;
  if (user == null) throw Exception('User not logged in');
  // Reuse the getFarmerReviews method but with current user's ID
  return ref.read(buyerRepositoryProvider).getFarmerReviews(int.parse(user.id));
});

class MyReviewsScreen extends ConsumerWidget {
  const MyReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(myReviewsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Reviews')),
      body: reviewsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (data) {
          if (data.reviews.isEmpty) {
            return const Center(child: Text('No reviews yet'));
          }

          return ListView.builder(
            itemCount: data.reviews.length + 1, // +1 for the header
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _SummaryCard(
                  averageRating: data.averageRating,
                  totalReviews: data.totalReviews,
                  ratingDistribution: data.ratingDistribution,
                );
              }
              final review = data.reviews[index - 1];
              return _ReviewCard(review: review);
            },
          );
        },
      ),
    );
  }
}

class _ReviewCard extends ConsumerStatefulWidget {
  final Review review;
  const _ReviewCard({required this.review});

  @override
  ConsumerState<_ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends ConsumerState<_ReviewCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final reviewerName = widget.review.reviewer?['name'] ?? 'Buyer';
    final date = DateTime.tryParse(widget.review.createdAt);
    final formattedDate = date != null ? DateFormat('MMM dd, yyyy').format(date) : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Header Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Image (or Initial)
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2), 
                      borderRadius: BorderRadius.circular(8), // Square/Rounded for product
                      image: widget.review.productImage != null 
                        ? DecorationImage(
                            image: NetworkImage('${AppUrls.baseUrl.replaceAll('/api', '')}/storage/${widget.review.productImage}'),
                            fit: BoxFit.cover,
                          )
                        : null,
                    ),
                    child: widget.review.productImage == null 
                      ? Center(
                          child: Text(
                            reviewerName.isNotEmpty ? reviewerName[0].toUpperCase() : 'B',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[800],
                            ),
                          ),
                        ) 
                      : null,
                  ),
                  const SizedBox(width: 16),
                  
                  // Name and Rating
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.review.productName ?? reviewerName, // Show Product Name primarily
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        if (widget.review.productName != null) // Show buyer name below if product shown
                           Text('Buyer: $reviewerName', style: const TextStyle(fontSize: 12, color: Colors.grey)),

                        const SizedBox(height: 4),
                        RatingBarIndicator(
                          rating: widget.review.rating.toDouble(),
                          itemBuilder: (context, index) => const Icon(Icons.star, color: Colors.amber),
                          itemCount: 5,
                          itemSize: 14.0,
                        ),
                         const SizedBox(height: 4),
                         Text(
                           formattedDate, 
                           style: const TextStyle(fontSize: 12, color: Colors.grey)
                        ),
                      ],
                    ),
                  ),
                  
                  // Expand Icon
                  Icon(
                    _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey[600],
                  ),
                ],
              ),

              // Expanded Content
              if (_isExpanded) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                     widget.review.comment ?? '',
                     style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ),
                
                 // Display Images
                if (widget.review.images.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.review.images.length,
                        itemBuilder: (context, imgIndex) {
                           final imgPath = widget.review.images[imgIndex];
                           return Padding(
                             padding: const EdgeInsets.only(right: 8.0),
                             child: ClipRRect(
                               borderRadius: BorderRadius.circular(8),
                               child: Image.network(
                                 '${AppUrls.baseUrl.replaceAll('/api', '')}/storage/$imgPath',
                                 width: 80, height: 80, fit: BoxFit.cover,
                                 errorBuilder: (_, __, ___) => Container(color: Colors.grey[300], width: 80, height: 80, child: const Icon(Icons.error)),
                               ),
                             ),
                           );
                        },
                      ),
                    ),
                  ),

                const SizedBox(height: 16),
            
                // Like Button and Reply Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                     _ReviewLikeButton(review: widget.review),
                     
                     if (widget.review.replyComment == null || widget.review.replyComment!.isEmpty)
                      ElevatedButton.icon(
                        onPressed: () => _showReplyDialog(context, ref, widget.review.id),
                        icon: const Icon(Icons.reply, size: 16),
                        label: const Text('Reply'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),

                if (widget.review.replyComment != null && widget.review.replyComment!.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.green[50]?.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green[100]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                           children: [
                              Icon(Icons.subdirectory_arrow_right, size: 16, color: Colors.green[800]),
                              const SizedBox(width: 4),
                              Text('Your Reply', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green[900])),
                           ],
                        ),
                        const SizedBox(height: 4),
                        Text(widget.review.replyComment!, style: const TextStyle(fontSize: 14)),
                        if (widget.review.replyDate != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              DateFormat('MMM dd, yyyy • h:mm a').format(DateTime.parse(widget.review.replyDate!)),
                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                          ),
                      ],
                    ),
                  ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  void _showReplyDialog(BuildContext context, WidgetRef ref, int reviewId) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reply to Review'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter your response...', border: OutlineInputBorder()),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              try {
                Navigator.pop(ctx);
                await ref.read(buyerRepositoryProvider).replyToReview(reviewId, controller.text.trim());
                ref.refresh(myReviewsProvider); // Refresh list
                if (context.mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reply posted'), backgroundColor: Colors.green));
                }
              } catch (e) {
                if (context.mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red));
                }
              }
            },
            child: const Text('Post'),
          ),
        ],
      ),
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

class _SummaryCard extends StatelessWidget {
  final double averageRating;
  final int totalReviews;
  final Map<String, dynamic> ratingDistribution;

  const _SummaryCard({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingDistribution,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text('Overall Rating', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                averageRating.toStringAsFixed(1),
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.green),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingBarIndicator(
                    rating: averageRating,
                    itemBuilder: (context, index) => const Icon(Icons.star, color: Colors.amber),
                    itemCount: 5,
                    itemSize: 24.0,
                  ),
                  const SizedBox(height: 4),
                  Text('$totalReviews Reviews', style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
