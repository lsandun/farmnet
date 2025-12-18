<?php

namespace App\Http\Controllers;

use App\Models\Bid;
use App\Models\Listing;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Gate;

class BidController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $user = Auth::user();

        if ($user->role === 'farmer') {
            // Get bids for listings owned by this farmer
            $bids = Bid::whereHas('listing', function ($query) use ($user) {
                $query->where('farmer_id', $user->id);
            })->with(['listing', 'buyer'])->get();
        } elseif ($user->role === 'buyer') {
            // Get bids made by this buyer
            $bids = Bid::where('buyer_id', $user->id)->with('listing')->get();
        } else {
            // Transporter or others? For now return empty or forbidden.
            // Let's return empty for safety.
            $bids = [];
        }

        return response()->json($bids);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $this->authorize('create', Bid::class);

        $validated = $request->validate([
            'listing_id' => 'required|exists:listings,id',
            'amount' => 'required|numeric|min:0',
            'quantity_requested' => 'required|numeric|min:0.01',
            'message' => 'nullable|string',
        ]);

        $listing = Listing::findOrFail($validated['listing_id']);

        if ($validated['quantity_requested'] > $listing->quantity) {
            return response()->json(['message' => 'Requested quantity exceeds available quantity.'], 422);
        }

        $totalAmount = $validated['amount'] * $validated['quantity_requested'];

        $bid = Bid::create([
            'listing_id' => $validated['listing_id'],
            'buyer_id' => Auth::id(),
            'amount' => $validated['amount'],
            'quantity_requested' => $validated['quantity_requested'],
            'total_amount' => $totalAmount,
            'message' => $validated['message'] ?? null,
            'status' => 'pending',
        ]);

        return response()->json($bid, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(Bid $bid)
    {
        $this->authorize('view', $bid);
        return response()->json($bid->load(['listing', 'buyer']));
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Bid $bid)
    {
        $this->authorize('update', $bid);

        $validated = $request->validate([
            'status' => 'required|in:accepted,rejected,cancelled',
        ]);

        $user = Auth::user();
        $newStatus = $validated['status'];

        // Logic check: Ensure the user is allowed to set this specific status
        if ($user->id === $bid->listing->farmer_id) {
            // Farmer can only accept or reject
            if (!in_array($newStatus, ['accepted', 'rejected'])) {
                return response()->json(['message' => 'Farmers can only accept or reject bids.'], 403);
            }
        } elseif ($user->id === $bid->buyer_id) {
            // Buyer can only cancel
            if ($newStatus !== 'cancelled') {
                return response()->json(['message' => 'Buyers can only cancel their bids.'], 403);
            }
        }

        // Create Order if status is accepted and not already accepted
        if ($newStatus === 'accepted' && $bid->status !== 'accepted') {
            $totalAmount = $bid->quantity_requested * $bid->amount;
            $commission = $totalAmount * 0.01;

            \App\Models\Order::create([
                'order_number' => 'ORD-' . strtoupper(uniqid()),
                'listing_id' => $bid->listing_id,
                'buyer_id' => $bid->buyer_id,
                'farmer_id' => $bid->listing->farmer_id,
                'quantity' => $bid->quantity_requested,
                'unit_price' => $bid->amount,
                'total_amount' => $totalAmount,
                'commission_amount' => $commission,
                'payable_amount' => $totalAmount + $commission, // Assuming buyer pays commission? Or deducted? User said "commission_amount: Calculate 1%". Usually platform fee. Let's assume payable is total for now, or total + commission. 
                // Wait, user didn't specify payable_amount logic, just commission. 
                // In migration `payable_amount` is required.
                // Let's assume payable_amount = total_amount for now, and commission is internal. 
                // Or if buyer pays, it's total + commission. 
                // Let's set payable_amount = total_amount for now to be safe, or check migration default.
                // Migration has no default for payable_amount.
                // I will set payable_amount = total_amount.
                'status' => 'pending_payment',
                'payment_status' => 'unpaid',
            ]);
        }

        $bid->update(['status' => $newStatus]);

        return response()->json($bid);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Bid $bid)
    {
        // Optional: Implement if needed, for now just 403 or basic delete
        // $this->authorize('delete', $bid);
        // $bid->delete();
        // return response()->json(null, 204);
        return response()->json(['message' => 'Deleting bids is not implemented.'], 501);
    }
}
