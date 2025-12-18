<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Listing extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'farmer_id',
        'category_id',
        'title',
        'description',
        'quantity',
        'unit',
        'price_per_unit',
        'currency',
        'pickup_location_address',
        'pickup_latitude',
        'pickup_longitude',
        'harvest_date',
        'expiry_date',
        'images',
        'status',
        'pickup_district',
    ];

    protected $casts = [
        'images' => 'array',
        'harvest_date' => 'date',
        'expiry_date' => 'date',
        'quantity' => 'decimal:2',
        'price_per_unit' => 'decimal:2',
        'pickup_latitude' => 'decimal:8',
        'pickup_longitude' => 'decimal:8',
    ];

    public function farmer()
    {
        return $this->belongsTo(User::class, 'farmer_id');
    }

    public function category()
    {
        return $this->belongsTo(Category::class);
    }

    public function bids()
    {
        return $this->hasMany(Bid::class);
    }
}
