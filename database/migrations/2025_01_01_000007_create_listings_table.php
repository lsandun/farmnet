<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::create('listings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('farmer_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('category_id')->constrained()->cascadeOnDelete();
            $table->string('title');
            $table->text('description');
            $table->decimal('quantity', 10, 2);
            $table->string('unit', 20);
            $table->decimal('price_per_unit', 12, 2);
            $table->string('currency', 3)->default('USD');
            $table->text('pickup_location_address');
            $table->decimal('pickup_latitude', 10, 8)->nullable();
            $table->decimal('pickup_longitude', 11, 8)->nullable();
            $table->date('harvest_date');
            $table->date('expiry_date')->nullable();
            $table->json('images');
            $table->enum('status', ['draft', 'posted', 'deal_confirmed', 'sold', 'expired', 'archived'])->default('posted');
            $table->softDeletes();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('listings');
    }
};
