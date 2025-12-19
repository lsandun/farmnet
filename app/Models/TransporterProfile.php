<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class TransporterProfile extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'company_name',
        'license_number',
        'fleet_size',
        'service_area_radius_km',
        'base_location_address',
        'base_latitude',
        'base_longitude',
        'is_verified_transporter',
        'vehicle_type',
        'vehicle_number',
        'location_address',
        'is_available',
    ];

    protected $casts = [
        'is_verified_transporter' => 'boolean',
        'base_latitude' => 'decimal:8',
        'base_longitude' => 'decimal:8',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
