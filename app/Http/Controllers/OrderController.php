<?php

namespace App\Http\Controllers;

use App\Models\Order;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class OrderController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $user = Auth::user();

        if ($user->role === 'farmer') {
            $orders = Order::where('farmer_id', $user->id)
                ->with(['listing', 'buyer', 'farmer'])
                ->get();
        } elseif ($user->role === 'buyer') {
            $orders = Order::where('buyer_id', $user->id)
                ->with(['listing', 'buyer', 'farmer'])
                ->get();
        } else {
            $orders = [];
        }

        return response()->json($orders);
    }

    /**
     * Get orders for the authenticated farmer.
     */
    public function getFarmerOrders(Request $request)
    {
        $user = Auth::user();

        // Check if user is a farmer? The requirement doesn't explicitly enforce it but logic implies it.
        // Assuming we return orders where the user is the farmer.
        $orders = Order::where('farmer_id', $user->id)
            ->with(['buyer', 'listing'])
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json($orders);
    }

    /**
     * Get orders for the authenticated buyer.
     */
    public function getBuyerOrders(Request $request)
    {
        $user = Auth::user();

        $orders = Order::where('buyer_id', $user->id)
            ->with(['listing.farmer']) // Load Listing and Farmer details
            ->withExists('reviews as is_reviewed') // Check if reviewed
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json($orders);
    }

    /**
     * Update the order status.
     */
    /**
     * Get active jobs for the authenticated transporter.
     */
    public function getTransporterJobs(Request $request)
    {
        $user = Auth::user();

        // Return orders assigned to this transporter that are NOT completed
        $orders = Order::where('transporter_id', $user->id)
            ->where('status', '!=', 'completed')
            ->with(['listing', 'buyer', 'farmer'])
            ->orderBy('updated_at', 'desc')
            ->get();

        return response()->json($orders);
    }

    /**
     * Get completed jobs for the authenticated transporter.
     */
    public function getTransporterHistory(Request $request)
    {
        $user = Auth::user();

        $orders = Order::where('transporter_id', $user->id)
            ->whereIn('status', ['delivered', 'completed'])
            ->with(['listing', 'buyer', 'farmer'])
            ->orderBy('updated_at', 'desc')
            ->get();

        return response()->json($orders);
    }

    /**
     * Get transporter statistics (Earnings & Job Count).
     */
    public function getTransporterStats(Request $request)
    {
        $user = Auth::user();

        // Count jobs that are 'delivered' or 'completed'
        $completedCount = Order::where('transporter_id', $user->id)
            ->whereIn('status', ['delivered', 'completed'])
            ->count();

        // MVP: Assume fixed earnings of 1500 LKR per delivery
        // In a real app, this would come from a 'delivery_fee' column
        $earnings = $completedCount * 1500;

        return response()->json([
            'completed_jobs' => $completedCount,
            'total_earnings' => $earnings
        ]);
    }

    /**
     * Update the order status.
     */
    public function updateStatus(Request $request, $id)
    {
        $request->validate([
            'status' => 'required|string',
        ]);

        $order = Order::findOrFail($id);
        $user = Auth::user();

        // Transporter Accepting Job
        if ($request->status === 'driver_assigned') {
            // Check if already assigned
            if ($order->transporter_id !== null) {
                return response()->json(['message' => 'Job already taken'], 400);
            }
            $order->transporter_id = $user->id;
        }

        // Verify Transporter Ownership for subsequent updates
        if (in_array($request->status, ['shipped', 'delivered'])) {
            if ($order->transporter_id !== $user->id) {
                return response()->json(['message' => 'Unauthorized'], 403);
            }
        }

        $order->update(['status' => $request->status]);

        return response()->json(['message' => 'Order status updated successfully', 'order' => $order]);
    }

    /**
     * Get available jobs for transporters (Ready for Pickup).
     */
    public function getAvailableJobs()
    {
        // Fetch orders where status is 'ready_for_pickup'
        // Also load listing and buyer details so the transporter knows where to go
        // Eager load: listing (for Pickup Address), buyer (for Delivery Address/Contact)
        // Note: Listing has 'pickup_location_address'. Buyer profile has address.
        // We need to ensure we can access these addresses.

        $orders = Order::where('status', 'ready_for_pickup')
            ->whereNull('transporter_id') // Ensure job is not doubly assigned
            ->with(['listing', 'buyer', 'buyer.buyerProfile', 'farmer.farmerProfile'])
            ->orderBy('updated_at', 'desc')
            ->get();

        return response()->json($orders);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'listing_id' => 'required|exists:listings,id',
            'quantity' => 'required|numeric|min:0.01',
            'offered_price' => 'required|numeric|min:0.01',
            'delivery_address' => 'required|string|max:500',
            'delivery_district' => 'required|string',
        ]);

        $user = Auth::user();

        if ($user->role !== 'buyer') {
            return response()->json(['message' => 'Only buyers can place orders.'], 403);
        }

        $listing = \App\Models\Listing::findOrFail($request->listing_id);

        // Prevent buying own listing
        if ($listing->farmer_id === $user->id) {
            return response()->json(['message' => 'You cannot buy your own listing.'], 403);
        }

        // Validate available quantity
        if ($listing->quantity < $request->quantity) {
            return response()->json(['message' => 'Insufficient quantity available.'], 400);
        }

        // Calculate Total Amount
        $total_amount = $request->quantity * $request->offered_price;

        $order = Order::create([
            'order_number' => 'ORD-' . strtoupper(uniqid()),
            'buyer_id' => $user->id,
            'farmer_id' => $listing->farmer_id,
            'listing_id' => $listing->id,
            'quantity' => $request->quantity,
            'unit_price' => $listing->price_per_unit,
            'offered_price' => $request->offered_price,
            'total_amount' => $total_amount,
            'payable_amount' => $total_amount,
            'status' => 'pending',
            'payment_status' => 'pending',
            'delivery_address' => $request->delivery_address,
            'delivery_district' => $request->delivery_district,
        ]);

        // Decrement Quantity
        $listing->decrement('quantity', $request->quantity);

        // Update status if sold out
        if ($listing->fresh()->quantity <= 0) {
            $listing->update(['status' => 'sold']);
        }

        return response()->json($order, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(Order $order)
    {
        $this->authorize('view', $order);
        return response()->json($order->load(['listing', 'buyer', 'farmer']));
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Order $order)
    {
        $this->authorize('update', $order);

        $validated = $request->validate([
            'status' => 'sometimes|string',
            'payment_status' => 'sometimes|string',
        ]);

        $order->update($validated);

        return response()->json($order);
    }
}
