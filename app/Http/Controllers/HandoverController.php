<?php

namespace App\Http\Controllers;

use App\Models\TransportJob;
use App\Models\Wallet;
use App\Models\WalletTransaction;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class HandoverController extends Controller
{
    /**
     * Generate QR code hash for the transport job.
     */
    public function getQrCode(Request $request, $id)
    {
        $transportJob = TransportJob::findOrFail($id);
        $user = $request->user();

        // Check permissions and state
        if ($transportJob->pickup_status === 'pending' && $transportJob->order->farmer_id === $user->id) {
            // Farmer generating QR for Pickup
            $dataString = "{$transportJob->id}|pending|{$transportJob->updated_at}";
            $hash = hash_hmac('sha256', $dataString, config('app.key'));

            return response()->json([
                'qr_hash' => $hash,
                'status' => 'pending',
                'description' => 'Scan this QR to confirm pickup',
            ]);
        }

        if ($transportJob->pickup_status === 'loaded' && $transportJob->delivery_status === 'in_transit' && $transportJob->transporter_id === $user->id) {
            // Transporter generating QR for Delivery
            $dataString = "{$transportJob->id}|in_transit|{$transportJob->updated_at}";
            $hash = hash_hmac('sha256', $dataString, config('app.key'));

            return response()->json([
                'qr_hash' => $hash,
                'status' => 'in_transit',
                'description' => 'Scan this QR to confirm delivery',
            ]);
        }

        return response()->json(['message' => 'QR code not available for current status or user.'], 403);
    }

    /**
     * Scan QR code to update status and trigger actions.
     */
    public function scanQr(Request $request, $id)
    {
        $request->validate([
            'qr_hash' => 'required|string',
        ]);

        $transportJob = TransportJob::with('order')->findOrFail($id);
        $user = $request->user();
        $qrHash = $request->input('qr_hash');

        // Scenario 1: Pickup (Farmer -> Transporter)
        if ($transportJob->pickup_status === 'pending' && $transportJob->transporter_id === $user->id) {
            // Verify Hash
            $expectedDataString = "{$transportJob->id}|pending|{$transportJob->updated_at}";
            $expectedHash = hash_hmac('sha256', $expectedDataString, config('app.key'));

            if (!hash_equals($expectedHash, $qrHash)) {
                throw ValidationException::withMessages(['qr_hash' => 'Invalid or expired QR code.']);
            }

            // Action: Update status to 'loaded'
            $transportJob->update([
                'pickup_status' => 'loaded',
                'pickup_verified_at' => now(),
            ]);

            return response()->json([
                'message' => 'Pickup confirmed. Job is now loaded.',
                'status' => 'loaded'
            ]);
        }

        // Scenario 2: Delivery (Transporter -> Buyer)
        if ($transportJob->delivery_status === 'in_transit' && $transportJob->order->buyer_id === $user->id) {
            // Verify Hash
            $expectedDataString = "{$transportJob->id}|in_transit|{$transportJob->updated_at}";
            $expectedHash = hash_hmac('sha256', $expectedDataString, config('app.key'));

            if (!hash_equals($expectedHash, $qrHash)) {
                throw ValidationException::withMessages(['qr_hash' => 'Invalid or expired QR code.']);
            }

            // Action: Update status to 'delivered'
            // Escrow Logic
            DB::transaction(function () use ($transportJob) {
                $transportJob->update([
                    'delivery_status' => 'delivered',
                    'delivery_verified_at' => now(),
                ]);

                $order = $transportJob->order;

                // Calculate net amount
                $netAmount = $order->total_amount - $order->commission_amount;

                // Find Farmer's Wallet
                $farmerWallet = Wallet::firstOrCreate(
                    ['user_id' => $order->farmer_id],
                    ['balance' => 0, 'currency' => 'LKR'] // Default currency
                );

                // Increment Farmer's Wallet Balance
                $farmerWallet->increment('balance', $netAmount);

                // Log transaction
                WalletTransaction::create([
                    'wallet_id' => $farmerWallet->id,
                    'type' => 'payment_in',
                    'amount' => $netAmount,
                    'reference_id' => $order->id,
                    'reference_type' => 'App\Models\Order',
                    'description' => 'Payment released for Order #' . $order->order_number,
                    'status' => 'completed',
                ]);

                // Update Order payment status
                $order->update(['payment_status' => 'released_to_seller']);
            });

            return response()->json([
                'message' => 'Delivery confirmed. Payment released to farmer.',
                'status' => 'delivered'
            ]);
        }

        return response()->json(['message' => 'Invalid action or unauthorized.'], 403);
    }
}
