<?php

namespace Tests\Feature;

use App\Models\Bid;
use App\Models\Category;
use App\Models\Listing;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class OrderApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_order_is_created_when_bid_is_accepted()
    {
        Storage::fake('public');
        $farmer = User::factory()->create(['role' => 'farmer']);
        $category = Category::factory()->create();
        $listing = Listing::create([
            'farmer_id' => $farmer->id,
            'category_id' => $category->id,
            'title' => 'Test Listing',
            'description' => 'Test Description',
            'price_per_unit' => 100,
            'quantity' => 50,
            'unit' => 'kg',
            'pickup_location_address' => 'Jaffna',
            'pickup_latitude' => 9.6615,
            'pickup_longitude' => 80.0255,
            'harvest_date' => '2025-11-20',
            'expiry_date' => '2025-11-30',
            'status' => 'posted',
            'images' => [],
        ]);

        $buyer = User::factory()->create(['role' => 'buyer']);
        $bid = Bid::create([
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'amount' => 90,
            'quantity_requested' => 10,
            'total_amount' => 900,
            'status' => 'pending',
        ]);

        $response = $this->actingAs($farmer)->putJson("/api/bids/{$bid->id}", [
            'status' => 'accepted',
        ]);

        $response->assertStatus(200);

        $this->assertDatabaseHas('orders', [
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'farmer_id' => $farmer->id,
            'quantity' => 10,
            'unit_price' => 90,
            'total_amount' => 900,
            'status' => 'pending_payment',
        ]);
    }

    public function test_farmer_can_view_orders()
    {
        Storage::fake('public');
        $farmer = User::factory()->create(['role' => 'farmer']);
        $category = Category::factory()->create();
        $listing = Listing::create([
            'farmer_id' => $farmer->id,
            'category_id' => $category->id,
            'title' => 'Test Listing',
            'description' => 'Test Description',
            'price_per_unit' => 100,
            'quantity' => 50,
            'unit' => 'kg',
            'pickup_location_address' => 'Jaffna',
            'pickup_latitude' => 9.6615,
            'pickup_longitude' => 80.0255,
            'harvest_date' => '2025-11-20',
            'expiry_date' => '2025-11-30',
            'status' => 'posted',
            'images' => [],
        ]);

        $buyer = User::factory()->create(['role' => 'buyer']);

        // Manually create an order
        \App\Models\Order::create([
            'order_number' => 'ORD-123',
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'farmer_id' => $farmer->id,
            'quantity' => 10,
            'unit_price' => 90,
            'total_amount' => 900,
            'commission_amount' => 9,
            'payable_amount' => 900,
            'status' => 'pending_payment',
            'payment_status' => 'unpaid',
        ]);

        $response = $this->actingAs($farmer)->getJson('/api/orders');

        $response->assertStatus(200)
            ->assertJsonCount(1)
            ->assertJsonFragment(['order_number' => 'ORD-123']);
    }
}
