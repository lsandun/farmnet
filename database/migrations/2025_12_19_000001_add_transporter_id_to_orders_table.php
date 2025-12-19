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
        Schema::table('orders', function (Blueprint $table) {
            $table->foreignId('transporter_id')->nullable()->constrained('users')->nullOnDelete()->after('farmer_id');
            // Adding delivery_address AND delivery_district as well since they might be needed for the job details if not already present, though the error was specific to transporter_id. 
            // Looking at the dashboard code, it uses 'delivery_district' and 'delivery_address' in the job object. 
            // The job object comes from OrderController:getAvailableJobs/getTransporterJobs.
            // Let's check listing/buyer profile again.
            // Wait, the error is specifically about transporter_id. I will stick to that first.
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('orders', function (Blueprint $table) {
            $table->dropForeign(['transporter_id']);
            $table->dropColumn('transporter_id');
        });
    }
};
