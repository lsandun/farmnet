<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    public function test_farmer_registration()
    {
        $response = $this->postJson('/api/register', [
            'name' => 'Farmer John',
            'email' => 'farmer@example.com',
            'password' => 'password',
            'password_confirmation' => 'password',
            'role' => 'farmer',
        ]);

        $response->assertStatus(201);

        $this->assertDatabaseHas('users', ['email' => 'farmer@example.com', 'role' => 'farmer']);
        $this->assertDatabaseHas('farmer_profiles', ['user_id' => $response['user']['id']]);
    }

    public function test_buyer_registration()
    {
        $response = $this->postJson('/api/register', [
            'name' => 'Buyer Bob',
            'email' => 'buyer@example.com',
            'password' => 'password',
            'password_confirmation' => 'password',
            'role' => 'buyer',
        ]);

        $response->assertStatus(201);

        $this->assertDatabaseHas('users', ['email' => 'buyer@example.com', 'role' => 'buyer']);
        $this->assertDatabaseHas('buyer_profiles', ['user_id' => $response['user']['id']]);
    }

    public function test_transporter_registration()
    {
        $response = $this->postJson('/api/register', [
            'name' => 'Transporter Tom',
            'email' => 'transporter@example.com',
            'password' => 'password',
            'password_confirmation' => 'password',
            'role' => 'transporter',
        ]);

        $response->assertStatus(201);

        $this->assertDatabaseHas('users', ['email' => 'transporter@example.com', 'role' => 'transporter']);
        $this->assertDatabaseHas('transporter_profiles', ['user_id' => $response['user']['id']]);
    }

    public function test_login()
    {
        $user = User::factory()->create([
            'password' => bcrypt('password'),
            'role' => 'farmer',
        ]);

        $response = $this->postJson('/api/login', [
            'email' => $user->email,
            'password' => 'password',
        ]);

        $response->assertStatus(200)
            ->assertJsonStructure(['access_token', 'user']);
    }

    public function test_login_invalid_credentials()
    {
        $user = User::factory()->create([
            'password' => bcrypt('password'),
            'role' => 'farmer',
        ]);

        $response = $this->postJson('/api/login', [
            'email' => $user->email,
            'password' => 'wrongpassword',
        ]);

        $response->assertStatus(401);
    }

    public function test_me_endpoint()
    {
        $user = User::factory()->create(['role' => 'farmer']);
        $token = $user->createToken('test-token')->plainTextToken;

        $response = $this->withHeaders([
            'Authorization' => 'Bearer ' . $token,
        ])->getJson('/api/me');

        $response->assertStatus(200)
            ->assertJson(['id' => $user->id, 'email' => $user->email, 'role' => 'farmer']);
    }

    public function test_logout()
    {
        $user = User::factory()->create(['role' => 'farmer']);
        $tokenObj = $user->createToken('test-token');
        $token = $tokenObj->plainTextToken;
        $response = $this->withHeaders([
            'Authorization' => 'Bearer ' . $token,
        ])->postJson('/api/logout');

        $response->assertStatus(200);

        $this->assertDatabaseCount('personal_access_tokens', 0);
    }
}