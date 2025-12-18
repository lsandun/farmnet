<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\TransportJob;
use App\Models\TransportRoute;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

class TransportJobController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $user = Auth::user();

        if ($user->role === 'transporter') {
            $jobs = TransportJob::where('transporter_id', $user->id)
                ->with(['order', 'vehicle', 'transportRoute'])
                ->get();
        } else {
            // Farmer or Buyer - get jobs related to their orders
            $jobs = TransportJob::whereHas('order', function ($query) use ($user) {
                $query->where('farmer_id', $user->id)
                    ->orWhere('buyer_id', $user->id);
            })->with(['order', 'transporter', 'vehicle'])->get();
        }

        return response()->json($jobs);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'order_id' => 'required|exists:orders,id',
            'transport_route_id' => 'required|exists:transport_routes,id',
        ]);

        $user = Auth::user();
        $order = Order::findOrFail($validated['order_id']);
        $route = TransportRoute::findOrFail($validated['transport_route_id']);

        // 1. Ensure Order belongs to auth user (Buyer or Farmer)
        if ($order->buyer_id !== $user->id && $order->farmer_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized. You do not own this order.'], 403);
        }

        // 2. Ensure Route has enough capacity
        if ($route->available_capacity_weight < $order->quantity) {
            return response()->json(['message' => 'Not enough capacity on this route.'], 422);
        }

        // 3. Calculate Price
        // Assuming price_per_kg is set on the route. If null, maybe fallback or error?
        // User prompt said: "agreed_price: route.price_per_kg * order.quantity"
        $pricePerKg = $route->price_per_kg ?? 0; // Handle null gracefully or enforce validation on route creation
        $agreedPrice = $pricePerKg * $order->quantity;

        // Transaction to ensure atomicity
        return DB::transaction(function () use ($order, $route, $validated, $agreedPrice) {
            // Create Job
            $job = TransportJob::create([
                'order_id' => $order->id,
                'transporter_id' => $route->transporter_id,
                'vehicle_id' => $route->vehicle_id,
                'transport_route_id' => $route->id,
                'pickup_address' => $route->origin_address, // Or order pickup? Usually route origin matches order pickup area
                'delivery_address' => $route->destination_address, // Or order delivery?
                'agreed_price' => $agreedPrice,
                'pickup_status' => 'pending',
                'delivery_status' => 'in_transit', // Default from migration is in_transit? Wait, migration default for delivery is in_transit.
                // Migration: pickup_status default 'pending', delivery_status default 'in_transit'.
            ]);

            // Decrement Capacity
            $route->decrement('available_capacity_weight', (float) $order->quantity);

            // Update Order Status
            $order->update(['status' => 'ready_for_transport']);

            return response()->json($job, 201);
        });
    }

    /**
     * Display the specified resource.
     */
    public function show(TransportJob $transportJob)
    {
        $this->authorize('view', $transportJob);
        return response()->json($transportJob->load(['order', 'transporter', 'vehicle']));
    }
}
