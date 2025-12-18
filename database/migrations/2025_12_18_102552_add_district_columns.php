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
        Schema::table('listings', function (Blueprint $table) {
            $table->string('pickup_district')->after('price_per_unit')->nullable();
        });
        Schema::table('orders', function (Blueprint $table) {
            $table->string('delivery_district')->after('delivery_address')->nullable();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('listings', function (Blueprint $table) {
            $table->dropColumn('pickup_district');
        });
        Schema::table('orders', function (Blueprint $table) {
            $table->dropColumn('delivery_district');
        });
    }
};
