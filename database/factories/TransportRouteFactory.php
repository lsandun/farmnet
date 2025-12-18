<?php

namespace Database\Factories;

use App\Models\TransportRoute;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class TransportRouteFactory extends Factory
{
    protected $model = TransportRoute::class;

    public function definition()
    {
        return [
            'transporter_id' => User::factory(),
            'vehicle_id' => \App\Models\Vehicle::factory(),
            'origin_address' => $this->faker->address,
            'origin_lat' => $this->faker->latitude,
            'origin_lng' => $this->faker->longitude,
            'destination_address' => $this->faker->address,
            'destination_lat' => $this->faker->latitude,
            'destination_lng' => $this->faker->longitude,
            'departure_date' => now()->addDay(),
            'available_capacity_weight' => 1000,
            'price_per_km' => 100,
            'status' => 'active',
        ];
    }
}
