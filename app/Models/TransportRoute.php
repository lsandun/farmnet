<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class TransportRoute extends Model
{
    use HasFactory;

    protected $fillable = [
        'transporter_id',
        'vehicle_id',
        'origin_address',
        'origin_lat',
        'origin_lng',
        'destination_address',
        'destination_lat',
        'destination_lng',
        'departure_date',
        'available_capacity_weight',
        'price_per_km',
        'price_per_kg',
        'status',
    ];

    protected $casts = [
        'departure_date' => 'datetime',
        'available_capacity_weight' => 'decimal:2',
        'price_per_km' => 'decimal:2',
        'price_per_kg' => 'decimal:2',
        'origin_lat' => 'decimal:8',
        'origin_lng' => 'decimal:8',
        'destination_lat' => 'decimal:8',
        'destination_lng' => 'decimal:8',
    ];

    public function transporter()
    {
        return $this->belongsTo(User::class, 'transporter_id');
    }

    public function vehicle()
    {
        return $this->belongsTo(Vehicle::class);
    }
}
