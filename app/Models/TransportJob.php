<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class TransportJob extends Model
{
    use HasFactory;

    protected $fillable = [
        'order_id',
        'transporter_id',
        'vehicle_id',
        'transport_route_id',
        'pickup_address',
        'delivery_address',
        'agreed_price',
        'pickup_status',
        'delivery_status',
        'pickup_verified_at',
        'delivery_verified_at',
    ];

    protected $casts = [
        'agreed_price' => 'decimal:2',
        'pickup_verified_at' => 'datetime',
        'delivery_verified_at' => 'datetime',
    ];

    public function order()
    {
        return $this->belongsTo(Order::class);
    }

    public function transporter()
    {
        return $this->belongsTo(User::class, 'transporter_id');
    }

    public function vehicle()
    {
        return $this->belongsTo(Vehicle::class);
    }

    public function transportRoute()
    {
        return $this->belongsTo(TransportRoute::class);
    }
}
