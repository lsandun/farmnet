<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Vehicle extends Model
{
    use HasFactory;

    protected $fillable = [
        'transporter_id',
        'vehicle_type',
        'registration_number',
        'capacity_weight',
        'capacity_volume',
        'photos',
    ];

    protected $casts = [
        'capacity_weight' => 'decimal:2',
        'capacity_volume' => 'decimal:2',
        'photos' => 'array',
    ];

    public function transporter()
    {
        return $this->belongsTo(User::class, 'transporter_id');
    }

    public function transportRoutes()
    {
        return $this->hasMany(TransportRoute::class);
    }
}
