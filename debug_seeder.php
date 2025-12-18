<?php

use Database\Seeders\UserSeeder;
use Illuminate\Support\Facades\DB;

require __DIR__ . '/vendor/autoload.php';

$app = require __DIR__ . '/bootstrap/app.php';

$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

try {
    $seeder = new UserSeeder();
    $seeder->run();
    echo "Seeder ran successfully.\n";
} catch (\Exception $e) {
    file_put_contents('seeder_error.txt', $e->getMessage() . "\n" . $e->getTraceAsString());
    echo "Error written to seeder_error.txt\n";
}
