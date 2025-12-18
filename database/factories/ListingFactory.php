<?php

namespace Database\Factories;

use App\Models\Listing;
use App\Models\User;
use App\Models\Category;
use Illuminate\Database\Eloquent\Factories\Factory;

class ListingFactory extends Factory
{
    protected $model = Listing::class;

    public function definition()
    {
        return [
            'farmer_id' => User::factory(),
            'category_id' => Category::factory(),
            'title' => $this->faker->sentence,
            'description' => $this->faker->paragraph,
            'quantity' => $this->faker->numberBetween(10, 1000),
            'unit' => 'kg',
            'price_per_unit' => $this->faker->randomFloat(2, 1, 100),
            'currency' => 'LKR',
            'pickup_location_address' => $this->faker->address,
            'pickup_latitude' => $this->faker->latitude,
            'pickup_longitude' => $this->faker->longitude,
            'images' => ['image1.jpg'],
            'status' => 'posted',
            'harvest_date' => now(),
            'expiry_date' => now()->addDays(7),
        ];
    }
}
