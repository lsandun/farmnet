<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('transporter_profiles', function (Blueprint $table) {
            if (!Schema::hasColumn('transporter_profiles', 'vehicle_type')) {
                $table->string('vehicle_type')->nullable();
            }
            if (!Schema::hasColumn('transporter_profiles', 'vehicle_number')) {
                $table->string('vehicle_number')->nullable();
            }
            if (!Schema::hasColumn('transporter_profiles', 'location_address')) {
                $table->string('location_address')->nullable();
            }
            if (!Schema::hasColumn('transporter_profiles', 'is_available')) {
                $table->boolean('is_available')->default(true);
            }
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('transporter_profiles', function (Blueprint $table) {
            $table->dropColumn(['vehicle_type', 'vehicle_number', 'location_address', 'is_available']);
        });
    }
};
