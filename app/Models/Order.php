<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Order extends Model
{
    use HasFactory;

    protected $fillable = [
        'order_number',
        'listing_id',
        'buyer_id',
        'farmer_id',
        'quantity',
        'unit_price',
        'total_amount',
        'commission_amount',
        'payable_amount',
        'status',
        'payment_status',
        'escrow_transaction_id',
        'qr_code_hash',
        'delivery_address',
        'delivery_district',
    ];

    protected $casts = [
        'quantity' => 'decimal:2',
        'unit_price' => 'decimal:2',
        'total_amount' => 'decimal:2',
        'commission_amount' => 'decimal:2',
        'payable_amount' => 'decimal:2',
    ];

    public function listing()
    {
        return $this->belongsTo(Listing::class);
    }

    public function buyer()
    {
        return $this->belongsTo(User::class, 'buyer_id');
    }

    public function farmer()
    {
        return $this->belongsTo(User::class, 'farmer_id');
    }

    public function transportJob()
    {
        return $this->hasOne(TransportJob::class);
    }

    public function reviews()
    {
        return $this->hasMany(Review::class);
    }
}
