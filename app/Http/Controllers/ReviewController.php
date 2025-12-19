<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\Review;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class ReviewController extends Controller
{
    public function store(Request $request)
    {
        $request->validate([
            'order_id' => 'required|exists:orders,id',
            'rating' => 'required|integer|min:1|max:5',
            'comment' => 'nullable|string',
            'images.*' => 'image|mimes:jpeg,png,jpg,gif|max:2048', // Validation for images
        ]);

        $user = Auth::user();
        $order = Order::findOrFail($request->order_id);

        // Ensure user is the buyer of this order
        if ($order->buyer_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        // Ensure not already reviewed
        if (Review::where('order_id', $order->id)->exists()) {
            return response()->json(['message' => 'Order already reviewed'], 400);
        }

        $review = Review::create([
            'order_id' => $request->order_id,
            'reviewer_id' => $user->id,
            'reviewee_id' => $order->farmer_id, // Assuming reviewing the farmer
            'rating' => $request->rating,
            'comment' => $request->comment,
            'type' => 'farmer_review', // Default type
        ]);

        // Handle Images
        if ($request->hasFile('images')) {
            foreach ($request->file('images') as $image) {
                // Limit to 3 images handled in Frontend usually, but safe to just take all or slice
                $path = $image->store('review_images', 'public');
                \App\Models\ReviewImage::create([
                    'review_id' => $review->id,
                    'image_path' => $path,
                ]);
            }
        }

        return response()->json([
            'message' => 'Review submitted successfully',
            'review' => $review
        ], 201);
    }

    public function getFarmerReviews(Request $request, $userId)
    {
        $currentUserId = Auth::guard('sanctum')->id(); // Can be null if public

        $reviews = Review::where('reviewee_id', $userId)
            ->with(['reviewer', 'images', 'likes', 'order.listing.images']) // Load relations
            ->orderBy('created_at', 'desc')
            ->get();

        // Transform reviews to include custom fields
        $reviews->transform(function ($review) use ($currentUserId) {
            $review->likes_count = $review->likes->count();
            $review->is_liked_by_me = $currentUserId ? $review->likes->where('user_id', $currentUserId)->isNotEmpty() : false;
            unset($review->likes); // Remove raw likes array to save bandwidth
            return $review;
        });

        $averageRating = $reviews->avg('rating') ?? 0;
        $totalReviews = $reviews->count();

        // Count distribution
        $distribution = [
            5 => $reviews->where('rating', 5)->count(),
            4 => $reviews->where('rating', 4)->count(),
            3 => $reviews->where('rating', 3)->count(),
            2 => $reviews->where('rating', 2)->count(),
            1 => $reviews->where('rating', 1)->count(),
        ];

        return response()->json([
            'average_rating' => round($averageRating, 1),
            'total_reviews' => $totalReviews,
            'reviews' => $reviews,
            'rating_distribution' => $distribution
        ]);
    }

    public function toggleLike(Request $request, $id)
    {
        $user = Auth::user();
        $review = Review::findOrFail($id);

        $existingLike = \App\Models\ReviewLike::where('review_id', $review->id)
            ->where('user_id', $user->id)
            ->first();

        if ($existingLike) {
            $existingLike->delete();
            $isLiked = false;
        } else {
            \App\Models\ReviewLike::create([
                'review_id' => $review->id,
                'user_id' => $user->id,
            ]);
            $isLiked = true;
        }

        return response()->json([
            'likes_count' => $review->likes()->count(),
            'is_liked' => $isLiked
        ]);
    }

    public function reply(Request $request, $id)
    {
        $request->validate(['reply_comment' => 'required|string']);

        $user = Auth::user();
        $review = Review::findOrFail($id);

        if ($review->reviewee_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $review->update([
            'reply_comment' => $request->reply_comment,
            'reply_date' => now(),
        ]);

        return response()->json(['message' => 'Reply posted', 'review' => $review]);
    }
}
