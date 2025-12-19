<?php

namespace App\Http\Controllers;

use App\Models\Listing;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;

class ListingController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index(Request $request)
    {
        // Start with Active listings only
        // Start Query
        $query = Listing::with(['farmer', 'category']);

        // Filter: Farmer ID (For "My Stock" or specific farmer's profile)
        if ($request->has('farmer_id')) {
            $query->where('farmer_id', $request->farmer_id);
            // If viewing specific farmer, we might want to see all statuses OR just posted?
            // For now, let's NOT enforce 'posted' strictly if filtering by farmer_id, 
            // OR we can make status optional. 
            // But to be safe and match user request ("see ONLY my stuff"), 
            // we'll apply the status filter ONLY if farmer_id is NOT present (Public Market).
        } else {
            $query->where('status', 'posted'); // Public market only shows posted
        }

        // Filter: Category
        if ($request->has('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        // Filter: District
        if ($request->has('district') && !empty($request->district)) {
            $query->where('pickup_district', $request->district);
        }

        // Filter: Price Range
        if ($request->has('min_price') && !is_null($request->min_price)) {
            $query->where('price_per_unit', '>=', $request->min_price);
        }
        if ($request->has('max_price') && !is_null($request->max_price)) {
            $query->where('price_per_unit', '<=', $request->max_price);
        }

        // Filter: Minimum Quantity
        if ($request->has('min_qty') && !is_null($request->min_qty)) {
            $query->where('quantity', '>=', $request->min_qty);
        }

        // Filter: Search (Title or Description)
        if ($request->has('search') && !empty($request->search)) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('title', 'like', "%{$search}%")
                    ->orWhere('description', 'like', "%{$search}%");
            });
        }

        // Sorting
        if ($request->has('sort_by')) {
            switch ($request->sort_by) {
                case 'price_asc':
                    $query->orderBy('price_per_unit', 'asc');
                    break;
                case 'price_desc':
                    $query->orderBy('price_per_unit', 'desc');
                    break;
                case 'newest':
                    $query->orderBy('harvest_date', 'desc'); // Freshest first
                    break;
                default:
                    $query->latest();
            }
        } else {
            $query->latest();
        }

        return response()->json([
            'status' => 'success',
            'data' => $query->get()
        ]);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        // Access Control: Only farmers can create listings
        if ($request->user()->role !== 'farmer') {
            return response()->json(['message' => 'Only farmers can create listings.'], 403);
        }

        $validator = Validator::make($request->all(), [
            'category_id' => 'required|exists:categories,id',
            'title' => 'required|string|max:255',
            'description' => 'required|string',
            'quantity' => 'required|numeric|min:0',
            'min_order_qty' => 'nullable|numeric|min:0.1',
            'unit' => 'required|string|max:50', // e.g., kg, g, pcs
            'price_per_unit' => 'required|numeric|min:0',
            'currency' => 'required|string|size:3', // LKR
            'pickup_location_address' => 'required|string',
            'pickup_district' => 'required|string',
            'pickup_latitude' => 'nullable|numeric',
            'pickup_longitude' => 'nullable|numeric',
            'harvest_date' => 'required|date',
            'expiry_date' => 'required|date|after_or_equal:harvest_date',
            'images.*' => 'image|mimes:jpeg,png,jpg,gif|max:2048', // Max 2MB per image
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $imagePaths = [];
        if ($request->hasFile('images')) {
            foreach ($request->file('images') as $image) {
                $path = $image->store('listings', 'public');
                $imagePaths[] = $path;
            }
        }

        $listing = Listing::create([
            'farmer_id' => $request->user()->id,
            'category_id' => $request->category_id,
            'title' => $request->title,
            'description' => $request->description,
            'quantity' => $request->quantity,
            'min_order_qty' => $request->input('min_order_qty', 1),
            'unit' => $request->unit,
            'price_per_unit' => $request->price_per_unit,
            'currency' => $request->currency,
            'pickup_location_address' => $request->pickup_location_address,
            'pickup_district' => $request->pickup_district,
            'pickup_latitude' => $request->pickup_latitude,
            'pickup_longitude' => $request->pickup_longitude,
            'harvest_date' => $request->harvest_date,
            'expiry_date' => $request->expiry_date,
            'images' => $imagePaths, // Casted to array in model
            'status' => 'posted',
        ]);

        return response()->json($listing, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show($id)
    {
        $listing = Listing::with(['farmer', 'category'])->find($id);

        if (!$listing) {
            return response()->json(['message' => 'Listing not found'], 404);
        }

        return response()->json($listing);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $id)
    {
        $listing = Listing::find($id);

        if (!$listing) {
            return response()->json(['message' => 'Listing not found'], 404);
        }

        // Access Control: Only the owner can update
        if ($listing->farmer_id !== $request->user()->id) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $validator = Validator::make($request->all(), [
            'category_id' => 'exists:categories,id',
            'title' => 'string|max:255',
            'description' => 'string',
            'quantity' => 'numeric|min:0',
            'min_order_qty' => 'numeric|min:0.1',
            'unit' => 'string|max:50',
            'price_per_unit' => 'numeric|min:0',
            'currency' => 'string|size:3',
            'pickup_location_address' => 'string',
            'pickup_latitude' => 'nullable|numeric',
            'pickup_longitude' => 'nullable|numeric',
            'harvest_date' => 'date',
            'expiry_date' => 'date|after_or_equal:harvest_date',
            'images.*' => 'image|mimes:jpeg,png,jpg,gif|max:2048',
            'status' => 'in:active,sold,expired',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        // Handle Image Upload (Append or Replace logic could be complex, here we append if new images are sent)
        // For simplicity, if new images are provided, we'll add them to the existing list. 
        // A more robust solution would allow deleting specific images.
        $currentImages = $listing->images ?? [];
        if ($request->hasFile('images')) {
            foreach ($request->file('images') as $image) {
                $path = $image->store('listings', 'public');
                $currentImages[] = $path;
            }
        }

        $listing->update(array_merge(
            $request->except(['images', 'farmer_id']), // Prevent changing owner
            ['images' => $currentImages]
        ));

        return response()->json($listing);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Request $request, $id)
    {
        $listing = Listing::find($id);

        if (!$listing) {
            return response()->json(['message' => 'Listing not found'], 404);
        }

        // Access Control: Only the owner can delete
        if ($listing->farmer_id !== $request->user()->id) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        // Optional: Delete images from storage if needed, but we are using SoftDeletes so maybe keep them.

        $listing->delete();

        return response()->json(['message' => 'Listing deleted successfully']);
    }
}
