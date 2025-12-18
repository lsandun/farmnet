<?php

namespace App\Http\Controllers;

use App\Models\Vehicle;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class VehicleController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $user = Auth::user();
        // Only show vehicles belonging to the authenticated transporter
        $vehicles = Vehicle::where('transporter_id', $user->id)->get();
        return response()->json($vehicles);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $user = Auth::user();

        if ($user->role !== 'transporter') {
            return response()->json(['message' => 'Only transporters can add vehicles.'], 403);
        }

        $validated = $request->validate([
            'vehicle_type' => 'required|string|max:50',
            'registration_number' => 'required|string|max:50|unique:vehicles,registration_number',
            'capacity_weight' => 'required|numeric|min:0',
            'capacity_volume' => 'nullable|numeric|min:0',
            'photos' => 'nullable|array',
        ]);

        $vehicle = Vehicle::create([
            'transporter_id' => $user->id,
            'vehicle_type' => $validated['vehicle_type'],
            'registration_number' => $validated['registration_number'],
            'capacity_weight' => $validated['capacity_weight'],
            'capacity_volume' => $validated['capacity_volume'] ?? null,
            'photos' => $validated['photos'] ?? null,
        ]);

        return response()->json($vehicle, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(Vehicle $vehicle)
    {
        $this->authorize('view', $vehicle); // Assuming we might add a policy later, but for now let's just do ownership check or public view if needed.
        // For now, let's allow public view if it's part of a route, but this endpoint is usually for the owner.
        // Let's stick to basic ownership check for now or just return it.
        return response()->json($vehicle);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Vehicle $vehicle)
    {
        $user = Auth::user();

        if ($vehicle->transporter_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized.'], 403);
        }

        $validated = $request->validate([
            'vehicle_type' => 'sometimes|string|max:50',
            'registration_number' => 'sometimes|string|max:50|unique:vehicles,registration_number,' . $vehicle->id,
            'capacity_weight' => 'sometimes|numeric|min:0',
            'capacity_volume' => 'nullable|numeric|min:0',
            'photos' => 'nullable|array',
        ]);

        $vehicle->update($validated);

        return response()->json($vehicle);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Vehicle $vehicle)
    {
        $user = Auth::user();

        if ($vehicle->transporter_id !== $user->id) {
            return response()->json(['message' => 'Unauthorized.'], 403);
        }

        $vehicle->delete();

        return response()->json(null, 204);
    }
}
