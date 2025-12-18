<?php

namespace App\Http\Controllers;

use App\Models\TransportRoute;
use App\Models\Vehicle;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class TransportRouteController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index(Request $request)
    {
        $query = TransportRoute::query();

        // Eager load relationships
        $query->with(['transporter', 'vehicle']);

        // Filter by Origin (Partial Match)
        if ($request->has('origin')) {
            $query->where('origin_address', 'like', '%' . $request->input('origin') . '%');
        }

        // Filter by Destination (Partial Match)
        if ($request->has('destination')) {
            $query->where('destination_address', 'like', '%' . $request->input('destination') . '%');
        }

        // Filter by Date
        if ($request->has('date')) {
            $query->whereDate('departure_date', $request->input('date'));
        }

        // Filter by Minimum Capacity
        if ($request->has('min_capacity')) {
            $query->where('available_capacity_weight', '>=', $request->input('min_capacity'));
        }

        // Only show active routes
        $query->where('status', 'active');

        $routes = $query->get();

        return response()->json($routes);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $user = Auth::user();

        if ($user->role !== 'transporter') {
            return response()->json(['message' => 'Only transporters can publish routes.'], 403);
        }

        $validated = $request->validate([
            'vehicle_id' => 'required|exists:vehicles,id',
            'origin_address' => 'required|string',
            'origin_lat' => 'required|numeric',
            'origin_lng' => 'required|numeric',
            'destination_address' => 'required|string',
            'destination_lat' => 'required|numeric',
            'destination_lng' => 'required|numeric',
            'departure_date' => 'required|date|after:now',
            'available_capacity_weight' => 'required|numeric|min:0',
            'price_per_km' => 'nullable|numeric|min:0',
            'price_per_kg' => 'nullable|numeric|min:0',
        ]);

        // Verify vehicle ownership
        $vehicle = Vehicle::where('id', $validated['vehicle_id'])
            ->where('transporter_id', $user->id)
            ->first();

        if (!$vehicle) {
            return response()->json(['message' => 'Invalid vehicle or unauthorized.'], 403);
        }

        // Verify capacity
        if ($validated['available_capacity_weight'] > $vehicle->capacity_weight) {
            return response()->json(['message' => 'Available capacity cannot exceed vehicle capacity.'], 422);
        }

        $route = TransportRoute::create([
            'transporter_id' => $user->id,
            'vehicle_id' => $validated['vehicle_id'],
            'origin_address' => $validated['origin_address'],
            'origin_lat' => $validated['origin_lat'],
            'origin_lng' => $validated['origin_lng'],
            'destination_address' => $validated['destination_address'],
            'destination_lat' => $validated['destination_lat'],
            'destination_lng' => $validated['destination_lng'],
            'departure_date' => $validated['departure_date'],
            'available_capacity_weight' => $validated['available_capacity_weight'],
            'price_per_km' => $validated['price_per_km'] ?? null,
            'price_per_kg' => $validated['price_per_kg'] ?? null,
            'status' => 'active',
        ]);

        return response()->json($route, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(TransportRoute $transportRoute)
    {
        return response()->json($transportRoute->load(['transporter', 'vehicle']));
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, TransportRoute $transportRoute)
    {
        $user = Auth::user();

        if ($transportRoute->transporter_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized.'], 403);
        }

        $validated = $request->validate([
            'status' => 'sometimes|in:active,full,completed,cancelled',
            'available_capacity_weight' => 'sometimes|numeric|min:0',
        ]);

        $transportRoute->update($validated);

        return response()->json($transportRoute);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(TransportRoute $transportRoute)
    {
        $user = Auth::user();

        if ($transportRoute->transporter_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized.'], 403);
        }

        $transportRoute->delete();

        return response()->json(null, 204);
    }
}
