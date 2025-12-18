<?php

namespace Database\Factories;

use App\Models\TransportJob;
use App\Models\Order;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class TransportJobFactory extends Factory
{
    protected $model = TransportJob::class;

    public function definition()
    {
        return [
            'order_id' => Order::factory(),
            'transporter_id' => User::factory(),
            'vehicle_id' => \App\Models\Vehicle::factory(),
            'transport_route_id' => \App\Models\TransportRoute::factory(),
            'pickup_address' => $this->faker->address,
            'delivery_address' => $this->faker->address,
            'agreed_price' => $this->faker->randomFloat(2, 50, 500),
            'pickup_status' => 'pending',
            'delivery_status' => 'in_transit',
        ];
    }
}
