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

class BidApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_buyer_can_place_bid()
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

        $response = $this->actingAs($buyer)->postJson('/api/bids', [
            'listing_id' => $listing->id,
            'amount' => 90,
            'quantity_requested' => 10,
            'message' => 'I want to buy',
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('bids', [
            'listing_id' => $listing->id,
            'buyer_id' => $buyer->id,
            'amount' => 90,
            'quantity_requested' => 10,
            'status' => 'pending',
        ]);
    }

    public function test_farmer_can_accept_bid()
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
        $this->assertDatabaseHas('bids', ['id' => $bid->id, 'status' => 'accepted']);
    }

    public function test_buyer_can_cancel_bid()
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

        $response = $this->actingAs($buyer)->putJson("/api/bids/{$bid->id}", [
            'status' => 'cancelled',
        ]);

        $response->assertStatus(200);
        $this->assertDatabaseHas('bids', ['id' => $bid->id, 'status' => 'cancelled']);
    }

    public function test_farmer_cannot_cancel_bid()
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
            'status' => 'cancelled',
        ]);

        $response->assertStatus(403);
    }
}
