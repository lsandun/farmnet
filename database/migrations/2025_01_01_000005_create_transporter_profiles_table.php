<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::create('transporter_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete()->unique();
            $table->string('company_name')->nullable();
            $table->string('license_number', 100)->nullable();
            $table->integer('fleet_size')->default(1);
            $table->integer('service_area_radius_km')->nullable();
            $table->text('base_location_address')->nullable();
            $table->decimal('base_latitude', 10, 8)->nullable();
            $table->decimal('base_longitude', 11, 8)->nullable();
            $table->boolean('is_verified_transporter')->default(false);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('transporter_profiles');
    }
};
