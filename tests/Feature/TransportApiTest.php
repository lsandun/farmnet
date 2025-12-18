<?php

namespace Tests\Feature;

use App\Models\TransportRoute;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;

class TransportApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_transporter_can_add_vehicle()
    {
        $transporter = User::factory()->create(['role' => 'transporter']);

        $response = $this->actingAs($transporter)->postJson('/api/vehicles', [
            'vehicle_type' => 'Truck',
            'registration_number' => 'WP-1234',
            'capacity_weight' => 1000,
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('vehicles', [
            'transporter_id' => $transporter->id,
            'registration_number' => 'WP-1234',
        ]);
    }

    public function test_transporter_can_publish_route()
    {
        $transporter = User::factory()->create(['role' => 'transporter']);
        $vehicle = Vehicle::create([
            'transporter_id' => $transporter->id,
            'vehicle_type' => 'Truck',
            'registration_number' => 'WP-1234',
            'capacity_weight' => 1000,
        ]);

        $response = $this->actingAs($transporter)->postJson('/api/transport-routes', [
            'vehicle_id' => $vehicle->id,
            'origin_address' => 'Colombo',
            'origin_lat' => 6.9271,
            'origin_lng' => 79.8612,
            'destination_address' => 'Kandy',
            'destination_lat' => 7.2906,
            'destination_lng' => 80.6337,
            'departure_date' => now()->addDay()->toDateTimeString(),
            'available_capacity_weight' => 500,
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('transport_routes', [
            'transporter_id' => $transporter->id,
            'origin_address' => 'Colombo',
        ]);
    }

    public function test_search_routes()
    {
        $transporter = User::factory()->create(['role' => 'transporter']);
        $vehicle = Vehicle::create([
            'transporter_id' => $transporter->id,
            'vehicle_type' => 'Truck',
            'registration_number' => 'WP-1234',
            'capacity_weight' => 1000,
        ]);

        TransportRoute::create([
            'transporter_id' => $transporter->id,
            'vehicle_id' => $vehicle->id,
            'origin_address' => 'Colombo Fort',
            'origin_lat' => 6.9271,
            'origin_lng' => 79.8612,
            'destination_address' => 'Kandy Town',
            'destination_lat' => 7.2906,
            'destination_lng' => 80.6337,
            'departure_date' => now()->addDay(),
            'available_capacity_weight' => 500,
            'status' => 'active',
        ]);

        $farmer = User::factory()->create(['role' => 'farmer']);

        // Search by origin
        $response = $this->actingAs($farmer)->getJson('/api/transport-routes?origin=Colombo');
        $response->assertStatus(200)
            ->assertJsonCount(1);

        // Search by min capacity
        $response = $this->actingAs($farmer)->getJson('/api/transport-routes?min_capacity=400');
        $response->assertStatus(200)
            ->assertJsonCount(1);

        // Search by min capacity (too high)
        $response = $this->actingAs($farmer)->getJson('/api/transport-routes?min_capacity=600');
        $response->assertStatus(200)
            ->assertJsonCount(0);
    }
}
