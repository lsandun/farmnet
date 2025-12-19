<?php

use App\Http\Controllers\AuthController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);

    Route::apiResource('listings', \App\Http\Controllers\ListingController::class);
    Route::apiResource('bids', \App\Http\Controllers\BidController::class);

    Route::get('/farmer/orders', [\App\Http\Controllers\OrderController::class, 'getFarmerOrders']);
    Route::get('/buyer/orders', [\App\Http\Controllers\OrderController::class, 'getBuyerOrders']);
    Route::put('/orders/{id}/status', [\App\Http\Controllers\OrderController::class, 'updateStatus']);
    Route::get('/transporter/jobs', [\App\Http\Controllers\OrderController::class, 'getAvailableJobs']);
    Route::get('/transporter/my-jobs', [\App\Http\Controllers\OrderController::class, 'getTransporterJobs']);
    Route::apiResource('orders', \App\Http\Controllers\OrderController::class);
    Route::apiResource('vehicles', \App\Http\Controllers\VehicleController::class);
    Route::apiResource('transport-routes', \App\Http\Controllers\TransportRouteController::class);
    Route::apiResource('transport-jobs', \App\Http\Controllers\TransportJobController::class);

    // QR Handover Routes
    Route::get('/transport-jobs/{id}/qr', [\App\Http\Controllers\HandoverController::class, 'getQrCode']);
    Route::post('/transport-jobs/{id}/scan', [\App\Http\Controllers\HandoverController::class, 'scanQr']);
});

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');
