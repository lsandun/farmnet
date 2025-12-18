<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Listing;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ListingApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_farmer_can_create_listing()
    {
        Storage::fake('public');

        $farmer = User::factory()->create(['role' => 'farmer']);
        $category = Category::create(['name' => 'Veg', 'slug' => 'veg']);

        Sanctum::actingAs($farmer);

        $response = $this->postJson('/api/listings', [
            'category_id' => $category->id,
            'title' => 'Fresh Carrots',
            'description' => 'Organic carrots from Nuwara Eliya',
            'quantity' => 100,
            'unit' => 'kg',
            'price_per_unit' => 250,
            'currency' => 'LKR',
            'pickup_location_address' => '123 Farm Rd',
            'harvest_date' => '2025-12-01',
            'expiry_date' => '2025-12-10',
            'images' => [
                UploadedFile::fake()->image('carrot.jpg')
            ]
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('listings', ['title' => 'Fresh Carrots']);

        // Verify file storage
        $listing = Listing::first();
        $this->assertNotNull($listing->images);
        $this->assertCount(1, $listing->images);
        Storage::disk('public')->assertExists($listing->images[0]);
    }

    public function test_buyer_cannot_create_listing()
    {
        $buyer = User::factory()->create(['role' => 'buyer']);

        Sanctum::actingAs($buyer);

        $response = $this->postJson('/api/listings', [
            'title' => 'Should Fail',
        ]);

        $response->assertStatus(403);
    }

    public function test_list_listings()
    {
        $farmer = User::factory()->create(['role' => 'farmer']);
        $category = Category::create(['name' => 'Fruits', 'slug' => 'fruits']);

        Listing::create([
            'farmer_id' => $farmer->id,
            'category_id' => $category->id,
            'title' => 'Banana',
            'description' => 'Yellow Banana',
            'quantity' => 50,
            'unit' => 'bunch',
            'price_per_unit' => 100,
            'currency' => 'LKR',
            'pickup_location_address' => 'Jaffna',
            'pickup_latitude' => 9.6615,
            'pickup_longitude' => 80.0255,
            'harvest_date' => '2025-11-20',
            'expiry_date' => '2025-11-30',
            'status' => 'posted',
            'images' => []
        ]);

        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $response = $this->getJson('/api/listings');

        $response->assertStatus(200)
            ->assertJsonStructure([
                'data' => [
                    '*' => ['id', 'title', 'price_per_unit', 'farmer', 'category']
                ]
            ]);
    }
}
