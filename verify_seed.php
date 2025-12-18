<?php

use App\Models\Category;
use App\Models\User;

require __DIR__ . '/vendor/autoload.php';

$app = require __DIR__ . '/bootstrap/app.php';

$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

echo "Categories Count: " . Category::count() . "\n";
echo "Users Count: " . User::count() . "\n";

$admin = User::where('email', 'admin@farmnet.com')->first();
echo "Admin Role: " . ($admin ? $admin->role : 'Not Found') . "\n";

$farmer = User::where('email', 'farmer@farmnet.com')->with('farmerProfile')->first();
echo "Farmer Profile: " . ($farmer && $farmer->farmerProfile ? 'Exists' : 'Missing') . "\n";

$buyer = User::where('email', 'buyer@farmnet.com')->with('buyerProfile')->first();
echo "Buyer Profile: " . ($buyer && $buyer->buyerProfile ? 'Exists' : 'Missing') . "\n";

$transporter = User::where('email', 'transporter@farmnet.com')->with('transporterProfile')->first();
echo "Transporter Profile: " . ($transporter && $transporter->transporterProfile ? 'Exists' : 'Missing') . "\n";
