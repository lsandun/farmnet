<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::create('transport_jobs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('order_id')->constrained()->cascadeOnDelete();
            $table->foreignId('transporter_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('vehicle_id')->constrained()->cascadeOnDelete();
            $table->foreignId('transport_route_id')->nullable()->constrained('transport_routes')->nullOnDelete();
            $table->text('pickup_address');
            $table->text('delivery_address');
            $table->decimal('agreed_price', 12, 2);
            $table->enum('pickup_status', ['pending', 'arrived', 'loaded'])->default('pending');
            $table->enum('delivery_status', ['in_transit', 'arrived', 'delivered'])->default('in_transit');
            $table->timestamp('pickup_verified_at')->nullable();
            $table->timestamp('delivery_verified_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('transport_jobs');
    }
};
