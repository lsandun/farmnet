<?php

namespace Database\Factories;

use App\Models\Order;
use App\Models\User;
use App\Models\Listing;
use Illuminate\Database\Eloquent\Factories\Factory;

class OrderFactory extends Factory
{
    protected $model = Order::class;

    public function definition()
    {
        return [
            'order_number' => $this->faker->unique()->numerify('ORD-#####'),
            'listing_id' => Listing::factory(), // Assuming ListingFactory exists, wait, it might not.
            'buyer_id' => User::factory(),
            'farmer_id' => User::factory(),
            'quantity' => $this->faker->numberBetween(1, 100),
            'unit_price' => $this->faker->randomFloat(2, 10, 100),
            'total_amount' => function (array $attributes) {
                return $attributes['quantity'] * $attributes['unit_price'];
            },
            'commission_amount' => function (array $attributes) {
                return $attributes['total_amount'] * 0.1;
            },
            'payable_amount' => function (array $attributes) {
                return $attributes['total_amount'] - $attributes['commission_amount'];
            },
            'status' => 'pending_payment',
            'payment_status' => 'unpaid',
        ];
    }
}
