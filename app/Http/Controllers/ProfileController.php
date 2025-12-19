<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use App\Models\User;
use App\Models\FarmerProfile;
use App\Models\BuyerProfile;
use App\Models\TransporterProfile;

class ProfileController extends Controller
{
    public function update(Request $request)
    {
        $user = Auth::user();

        // Validate basic user fields
        $request->validate([
            'name' => 'required|string|max:255',
            'phone' => 'nullable|string|max:20',
        ]);

        // Update User table
        $user->update([
            'name' => $request->name,
            'phone' => $request->phone,
        ]);

        // Role specific updates
        if ($user->role === 'farmer') {
            $request->validate([
                'farm_name' => 'nullable|string|max:255',
                'location_address' => 'nullable|string|max:255',
            ]);

            FarmerProfile::updateOrCreate(
                ['user_id' => $user->id],
                [
                    'farm_name' => $request->farm_name,
                    'location_address' => $request->location_address,
                ]
            );
        } elseif ($user->role === 'transporter') {
            $request->validate([
                'vehicle_type' => 'nullable|string|max:50',
                'vehicle_number' => 'nullable|string|max:50',
                'location_address' => 'nullable|string|max:255',
                'is_available' => 'sometimes|boolean',
            ]);

            // Prepare update data, only including fields present in request or maintaining existing
            // Note: existing approach overwrites entire row of fields passed to updateOrCreate's 2nd arg.
            // But vehicle_type etc are from form. is_available might come separately.
            // Better to use update method on the relationship or model instance.

            $profile = TransporterProfile::firstOrCreate(['user_id' => $user->id]);

            if ($request->has('vehicle_type'))
                $profile->vehicle_type = $request->vehicle_type;
            if ($request->has('vehicle_number'))
                $profile->vehicle_number = $request->vehicle_number;
            if ($request->has('location_address'))
                $profile->location_address = $request->location_address;
            if ($request->has('is_available'))
                $profile->is_available = $request->is_available;

            $profile->save();
        } elseif ($user->role === 'buyer') {
            $request->validate([
                'location_address' => 'nullable|string|max:255',
            ]);

            BuyerProfile::updateOrCreate(
                ['user_id' => $user->id],
                [
                    'location_address' => $request->location_address,
                ]
            );
        }

        // Refresh user to get latest data including relationships
        $user->load(['farmerProfile', 'buyerProfile', 'transporterProfile']);

        return response()->json([
            'message' => 'Profile updated successfully',
            'user' => $user
        ]);
    }
}
