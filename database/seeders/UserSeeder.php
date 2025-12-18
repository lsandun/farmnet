<?php

namespace Database\Seeders;

use App\Models\BuyerProfile;
use App\Models\FarmerProfile;
use App\Models\TransporterProfile;
use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Admin
        User::updateOrCreate(
            ['email' => 'admin@farmnet.com'],
            [
                'name' => 'Admin User',
                'password' => Hash::make('password'),
                'role' => 'admin',
                'status' => 'active',
                'is_verified' => true,
            ]
        );

        // Farmer
        $farmer = User::updateOrCreate(
            ['email' => 'farmer@farmnet.com'],
            [
                'name' => 'Saman Perera',
                'password' => Hash::make('password'),
                'role' => 'farmer',
                'status' => 'active',
                'is_verified' => true,
            ]
        );

        FarmerProfile::updateOrCreate(
            ['user_id' => $farmer->id],
            [
                'farm_name' => 'Green Valley Farm',
                'location_address' => '123, Hill Street, Nuwara Eliya',
                'latitude' => 6.9708,
                'longitude' => 80.7829,
                'bio' => 'Experienced vegetable farmer in Up Country.',
                'crop_specialization' => ['Carrot', 'Leeks', 'Potato'],
            ]
        );

        // Buyer
        $buyer = User::updateOrCreate(
            ['email' => 'buyer@farmnet.com'],
            [
                'name' => 'Keells Super',
                'password' => Hash::make('password'),
                'role' => 'buyer',
                'status' => 'active',
                'is_verified' => true,
            ]
        );

        BuyerProfile::updateOrCreate(
            ['user_id' => $buyer->id],
            [
                'company_name' => 'Keells Supermarkets',
                'business_registration_number' => 'BR123456',
                'preferred_crops' => ['Vegetables', 'Fruits'],
                'location_address' => 'Colombo 02',
                'latitude' => 6.9271,
                'longitude' => 79.8612,
            ]
        );

        // Transporter
        $transporter = User::updateOrCreate(
            ['email' => 'transporter@farmnet.com'],
            [
                'name' => 'Kamal Transport',
                'password' => Hash::make('password'),
                'role' => 'transporter',
                'status' => 'active',
                'is_verified' => true,
            ]
        );

        TransporterProfile::updateOrCreate(
            ['user_id' => $transporter->id],
            [
                'company_name' => 'Kamal Logistics',
                'license_number' => 'TL-98765',
                'fleet_size' => 5,
                'service_area_radius_km' => 100,
                'base_location_address' => 'Dambulla',
                'base_latitude' => 7.8731,
                'base_longitude' => 80.7718,
                'is_verified_transporter' => true,
            ]
        );
    }
}
