<?php

use App\Models\User;
use Illuminate\Support\Facades\Hash;

require __DIR__ . '/vendor/autoload.php';

$app = require __DIR__ . '/bootstrap/app.php';

$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Config;

Config::set('database.default', 'sqlite');
Config::set('database.connections.sqlite.database', ':memory:');

Artisan::call('migrate');

try {
    $user = User::create([
        'name' => 'Debug User',
        'email' => 'debug' . uniqid() . '@example.com',
        'password' => Hash::make('password'),
        'role' => 'farmer',
    ]);

    echo "User created with ID: " . $user->id . "\n";
    echo "Role attribute: " . $user->role . "\n";
    echo "ToArray role: " . ($user->toArray()['role'] ?? 'MISSING') . "\n";

    $user->refresh();
    echo "Refreshed Role attribute: " . $user->role . "\n";
    echo "Refreshed ToArray role: " . ($user->toArray()['role'] ?? 'MISSING') . "\n";

} catch (\Exception $e) {
    echo "Error: " . $e->getMessage() . "\n";
}
