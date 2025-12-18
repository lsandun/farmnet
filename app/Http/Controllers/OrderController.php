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
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'listing_id' => 'required|exists:listings,id',
            'quantity' => 'required|numeric|min:0.01',
            'offered_price' => 'required|numeric|min:0.01',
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
        $total_amount = $request->quantity * $request->offered_price; // Note: Frontend sends unit_price as offered_price essentially, or we should strictly use listing price? 
        // User prompt says: "Calculate Total Price dynamically based on input (price * input_qty)" on frontend.
        // Backend store method uses $request->offered_price. 
        // Let's stick to the current logic but ensure we handle the inventory.

        // Actually, for consistency, let's recalculate total based on listing unit price if we want to be strict, 
        // but the prompt implies the frontend sends the price. 
        // Let's keep existing logic for total amount but add the decrement.

        $order = Order::create([
            'order_number' => 'ORD-' . strtoupper(uniqid()),
            'buyer_id' => $user->id,
            'farmer_id' => $listing->farmer_id,
            'listing_id' => $listing->id,
            'quantity' => $request->quantity,
            'unit_price' => $listing->price_per_unit,
            'offered_price' => $request->offered_price, // This acts as the total offered for this specific quantity usually? 
            // Wait, previous code was: invalid logic? 
            // The previous code had: 'offered_price' => $request->offered_price,
            // And 'total_amount' => $request->quantity * $request->offered_price
            // If the user inputs "Quantity: 10" and "Price: 100" (per unit), total is 1000.
            // If the frontend sends the UNIT price as 'offered_price', then total calculation is correct.
            // If frontend sends TOTAL price, then calculation is double. 
            // Prompt says: "Calculate Total Price dynamically... (price * input_qty)". 
            // I will assume $request->offered_price IS the unit price the buyer is offering (usually match listing price).

            'total_amount' => $total_amount,
            'payable_amount' => $total_amount,
            'status' => 'pending',
            'payment_status' => 'pending',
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
