<?php

namespace Tests\Feature;

use App\Models\Order;
use App\Models\TransportRoute;
use App\Models\User;
use App\Models\Vehicle;
use App\Models\Listing;
use App\Models\Category;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class TransportBookingTest extends TestCase
{
    use RefreshDatabase;

    public function test_farmer_can_book_transport()
    {
        Storage::fake('public');

        // 1. Setup Data
        $transporter = User::factory()->create(['role' => 'transporter']);
        $vehicle = Vehicle::create([
            'transporter_id' => $transporter->id,
            'vehicle_type' => 'Truck',
            'registration_number' => 'WP-1234',
            'capacity_weight' => 1000,
        ]);

        $route = TransportRoute::create([
            'transporter_id' => $transporter->id,
            'vehicle_id' => $vehicle->id,
            'origin_address' => 'Colombo',
            'origin_lat' => 6.9271,
            'origin_lng' => 79.8612,
            'destination_address' => 'Kandy',
            'destination_lat' => 7.2906,
            'destination_lng' => 80.6337,
            'departure_date' => now()->addDay(),
            'available_capacity_weight' => 500,
            'price_per_kg' => 10,
            'status' => 'active',
        ]);

        $farmer = User::factory()->create(['role' => 'farmer']);
        $buyer = User::factory()->create(['role' => 'buyer']);
        $category = Category::factory()->create();

        $listing = Listing::create([
            'farmer_id' => $farmer->id,
            'category_id' => $category->id,
            'title' => 'Test Listing',
            'description' => 'Test Description',
            'price_per_unit' => 100,
            'quantity' => 50,
            'unit' => 'kg',
            'pickup_location_address' => 'Colombo',
            'pickup_latitude' => 6.9271,
            'pickup_longitude' => 79.8612,
            'harvest_date' => '2025-11-20',
            'expiry_date' => '2025-11-30',
            'status' => 'posted',
            'images' => [],
        ]);

        $order = Order::create([
            'order_number' => 'ORD-123',
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'farmer_id' => $farmer->id,
            'quantity' => 100, // 100kg
            'unit_price' => 100,
            'total_amount' => 10000,
            'payable_amount' => 10000,
            'status' => 'pending_payment',
        ]);

        // 2. Book Transport
        $response = $this->actingAs($farmer)->postJson('/api/transport-jobs', [
            'order_id' => $order->id,
            'transport_route_id' => $route->id,
        ]);

        $response->assertStatus(201);

        // 3. Verify Job Created
        $this->assertDatabaseHas('transport_jobs', [
            'order_id' => $order->id,
            'transporter_id' => $transporter->id,
            'agreed_price' => 1000, // 100kg * 10
        ]);

        // 4. Verify Route Capacity Decremented
        $this->assertDatabaseHas('transport_routes', [
            'id' => $route->id,
            'available_capacity_weight' => 400, // 500 - 100
        ]);

        // 5. Verify Order Status Updated
        $this->assertDatabaseHas('orders', [
            'id' => $order->id,
            'status' => 'ready_for_transport',
        ]);
    }

    public function test_cannot_book_if_capacity_exceeded()
    {
        Storage::fake('public');

        // Setup similar to above but with low capacity
        $transporter = User::factory()->create(['role' => 'transporter']);
        $vehicle = Vehicle::create([
            'transporter_id' => $transporter->id,
            'vehicle_type' => 'Truck',
            'registration_number' => 'WP-1234',
            'capacity_weight' => 1000,
        ]);

        $route = TransportRoute::create([
            'transporter_id' => $transporter->id,
            'vehicle_id' => $vehicle->id,
            'origin_address' => 'Colombo',
            'origin_lat' => 6.9271,
            'origin_lng' => 79.8612,
            'destination_address' => 'Kandy',
            'destination_lat' => 7.2906,
            'destination_lng' => 80.6337,
            'departure_date' => now()->addDay(),
            'available_capacity_weight' => 50, // Only 50kg available
            'price_per_kg' => 10,
            'status' => 'active',
        ]);

        $farmer = User::factory()->create(['role' => 'farmer']);
        $buyer = User::factory()->create(['role' => 'buyer']);
        $category = Category::factory()->create();

        $listing = Listing::create([
            'farmer_id' => $farmer->id,
            'category_id' => $category->id,
            'title' => 'Test Listing',
            'description' => 'Test Description',
            'price_per_unit' => 100,
            'quantity' => 50,
            'unit' => 'kg',
            'pickup_location_address' => 'Colombo',
            'pickup_latitude' => 6.9271,
            'pickup_longitude' => 79.8612,
            'harvest_date' => '2025-11-20',
            'expiry_date' => '2025-11-30',
            'status' => 'posted',
            'images' => [],
        ]);

        $order = Order::create([
            'order_number' => 'ORD-123',
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'farmer_id' => $farmer->id,
            'quantity' => 100, // Need 100kg
            'unit_price' => 100,
            'total_amount' => 10000,
            'payable_amount' => 10000,
            'status' => 'pending_payment',
        ]);

        $response = $this->actingAs($farmer)->postJson('/api/transport-jobs', [
            'order_id' => $order->id,
            'transport_route_id' => $route->id,
        ]);

        $response->assertStatus(422); // Unprocessable Entity
    }
}
