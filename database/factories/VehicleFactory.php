<?php

namespace Database\Factories;

use App\Models\Vehicle;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class VehicleFactory extends Factory
{
    protected $model = Vehicle::class;

    public function definition()
    {
        return [
            'transporter_id' => User::factory(),
            'vehicle_type' => 'Truck',
            'registration_number' => $this->faker->bothify('??-####'),
            'capacity_weight' => 1000,
            'capacity_volume' => 10,
            'photos' => [],
        ];
    }
}
