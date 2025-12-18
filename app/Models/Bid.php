<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Bid extends Model
{
    // use HasFactory;

    protected $fillable = [
        'listing_id',
        'buyer_id',
        'amount',
        'quantity_requested',
        'total_amount',
        'message',
        'status',
    ];

    protected $casts = [
        'amount' => 'decimal:2',
        'quantity_requested' => 'decimal:2',
        'total_amount' => 'decimal:2',
    ];

    public function listing()
    {
        return $this->belongsTo(Listing::class);
    }

    public function buyer()
    {
        return $this->belongsTo(User::class, 'buyer_id');
    }
}
