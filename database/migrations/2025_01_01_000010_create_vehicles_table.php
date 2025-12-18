<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::create('vehicles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('transporter_id')->constrained('users')->cascadeOnDelete();
            $table->string('vehicle_type', 50);
            $table->string('registration_number', 50);
            $table->decimal('capacity_weight', 10, 2); // kg
            $table->decimal('capacity_volume', 10, 2)->nullable(); // m3
            $table->json('photos')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('vehicles');
    }
};
