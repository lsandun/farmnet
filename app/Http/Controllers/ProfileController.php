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

        // Validate basic user fields and image
        $request->validate([
            'name' => 'required|string|max:255',
            'phone' => 'nullable|string|max:20',
            'image' => 'nullable|image|max:2048', // 2MB Max
        ]);

        // Handle Image Upload
        if ($request->hasFile('image')) {
            $path = $request->file('image')->store('profiles', 'public');
            $user->profile_image = 'profiles/' . basename($path); // Store relative path or full 'storage/profiles/...' depending on setup. 
            // In ListingController we used just the path. Let's consistency check.
            // Usually storage link makes 'public/storage' map to 'storage/app/public'.
            // If I store in 'profiles' disk 'public', file is at 'storage/app/public/profiles/file.jpg'.
            // URL is '.../storage/profiles/file.jpg'.
            // Listing uses: $request->file('image')->store('listings', 'public');
            // And stores: "listings/..." in DB.
            // Frontend prepends base url + /storage/.
            $user->profile_image = $path; // 'profiles/filename.jpg'
        }

        // Update User table
        $user->name = $request->name;
        $user->phone = $request->phone;
        $user->save();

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

            $profile = TransporterProfile::firstOrCreate(['user_id' => $user->id]);

            if ($request->has('vehicle_type'))
                $profile->vehicle_type = $request->vehicle_type;
            if ($request->has('vehicle_number'))
                $profile->vehicle_number = $request->vehicle_number;
            if ($request->has('location_address'))
                $profile->location_address = $request->location_address;
            if ($request->has('is_available'))
                $profile->is_available = filter_var($request->is_available, FILTER_VALIDATE_BOOLEAN);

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

        // Refresh user to get latest data
        $user->refresh();
        $user->load(['farmerProfile', 'buyerProfile', 'transporterProfile']);

        return response()->json([
            'message' => 'Profile updated successfully',
            'user' => $user
        ]);
    }
}
