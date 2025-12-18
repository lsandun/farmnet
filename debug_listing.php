<?php

use App\Models\Category;
use App\Models\Listing;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

require __DIR__ . '/vendor/autoload.php';

$app = require __DIR__ . '/bootstrap/app.php';

$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

try {
    echo "Creating Farmer...\n";
    $farmer = User::create([
        'name' => 'Farmer Debug',
        'email' => 'farmer_debug@example.com',
        'password' => Hash::make('password'),
        'role' => 'farmer',
    ]);

    echo "Creating Category...\n";
    $category = Category::create([
        'name' => 'Debug Cat',
        'slug' => 'debug-cat'
    ]);

    echo "Creating Listing...\n";
    $listing = Listing::create([
        'farmer_id' => $farmer->id,
        'category_id' => $category->id,
        'title' => 'Debug Banana',
        'description' => 'Yellow Debug Banana',
        'quantity' => 50,
        'unit' => 'bunch',
        'price_per_unit' => 100,
        'currency' => 'LKR',
        'pickup_location_address' => 'Jaffna',
        'pickup_latitude' => 9.6615,
        'pickup_longitude' => 80.0255,
        'harvest_date' => '2025-11-20',
        'expiry_date' => '2025-11-30',
        'status' => 'posted',
        'images' => []
    ]);

    echo "Listing Created ID: " . $listing->id . "\n";
    echo "Status: " . $listing->status . "\n";

} catch (\Exception $e) {
    echo "Error: " . $e->getMessage() . "\n";
    echo "Trace: " . $e->getTraceAsString() . "\n";
}
