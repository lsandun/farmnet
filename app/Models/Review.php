<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Review extends Model
{
    use HasFactory;

    protected $fillable = [
        'order_id',
        'reviewer_id',
        'reviewee_id',
        'rating',
        'comment',
        'type',
        'reply_comment',
        'reply_date'
    ];

    public function reviewer()
    {
        return $this->belongsTo(User::class, 'reviewer_id');
    }

    public function reviewee()
    {
        return $this->belongsTo(User::class, 'reviewee_id');
    }

    public function images()
    {
        return $this->hasMany(ReviewImage::class);
    }

    public function likes()
    {
        return $this->hasMany(ReviewLike::class);
    }

    // Duplicate reviewee method removed

    public function order()
    {
        return $this->belongsTo(Order::class);
    }
}
