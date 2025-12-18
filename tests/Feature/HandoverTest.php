<?php

namespace Tests\Feature;

use App\Models\Order;
use App\Models\TransportJob;
use App\Models\User;
use App\Models\Wallet;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class HandoverTest extends TestCase
{
    use RefreshDatabase;

    public function test_pickup_flow()
    {
        // Setup
        $farmer = User::factory()->create();
        $transporter = User::factory()->create();
        $order = Order::factory()->create(['farmer_id' => $farmer->id]);
        $job = TransportJob::factory()->create([
            'order_id' => $order->id,
            'transporter_id' => $transporter->id,
            'pickup_status' => 'pending',
            'delivery_status' => 'in_transit',
        ]);

        // 1. Farmer generates QR
        $response = $this->actingAs($farmer)->getJson("/api/transport-jobs/{$job->id}/qr");
        $response->assertStatus(200)
            ->assertJsonStructure(['qr_hash', 'status']);

        $qrHash = $response->json('qr_hash');

        // 2. Transporter scans QR
        $response = $this->actingAs($transporter)->postJson("/api/transport-jobs/{$job->id}/scan", [
            'qr_hash' => $qrHash,
        ]);

        $response->assertStatus(200)
            ->assertJson(['status' => 'loaded']);

        $this->assertDatabaseHas('transport_jobs', [
            'id' => $job->id,
            'pickup_status' => 'loaded',
        ]);
    }

    public function test_delivery_flow_and_escrow()
    {
        // Setup
        $farmer = User::factory()->create();
        $buyer = User::factory()->create();
        $transporter = User::factory()->create();

        $order = Order::factory()->create([
            'farmer_id' => $farmer->id,
            'buyer_id' => $buyer->id,
            'total_amount' => 1000,
            'commission_amount' => 100,
            'payment_status' => 'paid_escrow',
        ]);

        $job = TransportJob::factory()->create([
            'order_id' => $order->id,
            'transporter_id' => $transporter->id,
            'pickup_status' => 'loaded',
            'delivery_status' => 'in_transit',
        ]);

        // 1. Transporter generates QR
        $response = $this->actingAs($transporter)->getJson("/api/transport-jobs/{$job->id}/qr");
        $response->assertStatus(200)
            ->assertJsonStructure(['qr_hash', 'status']);

        $qrHash = $response->json('qr_hash');

        // 2. Buyer scans QR
        $response = $this->actingAs($buyer)->postJson("/api/transport-jobs/{$job->id}/scan", [
            'qr_hash' => $qrHash,
        ]);

        $response->assertStatus(200)
            ->assertJson(['status' => 'delivered']);

        // Assert Job Status
        $this->assertDatabaseHas('transport_jobs', [
            'id' => $job->id,
            'delivery_status' => 'delivered',
        ]);

        // Assert Order Payment Status
        $this->assertDatabaseHas('orders', [
            'id' => $order->id,
            'payment_status' => 'released_to_seller',
        ]);

        // Assert Farmer Wallet
        $this->assertDatabaseHas('wallets', [
            'user_id' => $farmer->id,
            'balance' => 900, // 1000 - 100
        ]);

        // Assert Transaction
        $this->assertDatabaseHas('wallet_transactions', [
            'amount' => 900,
            'type' => 'payment_in',
            'reference_id' => $order->id,
        ]);
    }

    public function test_invalid_qr_scan()
    {
        $farmer = User::factory()->create();
        $transporter = User::factory()->create();
        $order = Order::factory()->create(['farmer_id' => $farmer->id]);
        $job = TransportJob::factory()->create([
            'order_id' => $order->id,
            'transporter_id' => $transporter->id,
            'pickup_status' => 'pending',
        ]);

        $response = $this->actingAs($transporter)->postJson("/api/transport-jobs/{$job->id}/scan", [
            'qr_hash' => 'invalid_hash',
        ]);

        $response->assertStatus(422);
    }
}
