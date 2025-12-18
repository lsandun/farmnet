<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<\Database\Factories\UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * The attributes that are mass assignable.
     *
     * @var list<string>
     */
    protected $fillable = [
        'name',
        'email',
        'password',
        'phone',
        'role',
        'avatar',
        'is_verified',
        'status',
        'referrer_id',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'is_verified' => 'boolean',
        ];
    }

    // Relationships

    public function socialAccounts()
    {
        return $this->hasMany(SocialAccount::class);
    }

    public function wallet()
    {
        return $this->hasOne(Wallet::class);
    }

    public function farmerProfile()
    {
        return $this->hasOne(FarmerProfile::class);
    }

    public function buyerProfile()
    {
        return $this->hasOne(BuyerProfile::class);
    }

    public function transporterProfile()
    {
        return $this->hasOne(TransporterProfile::class);
    }

    public function listings()
    {
        return $this->hasMany(Listing::class, 'farmer_id');
    }

    public function bids()
    {
        return $this->hasMany(Bid::class, 'buyer_id');
    }

    public function ordersAsBuyer()
    {
        return $this->hasMany(Order::class, 'buyer_id');
    }

    public function ordersAsFarmer()
    {
        return $this->hasMany(Order::class, 'farmer_id');
    }

    public function vehicles()
    {
        return $this->hasMany(Vehicle::class, 'transporter_id');
    }

    public function transportRoutes()
    {
        return $this->hasMany(TransportRoute::class, 'transporter_id');
    }

    public function transportJobs()
    {
        return $this->hasMany(TransportJob::class, 'transporter_id');
    }

    public function reviewsWritten()
    {
        return $this->hasMany(Review::class, 'reviewer_id');
    }

    public function reviewsReceived()
    {
        return $this->hasMany(Review::class, 'reviewee_id');
    }

    public function supportTickets()
    {
        return $this->hasMany(SupportTicket::class);
    }

    public function favorites()
    {
        return $this->hasMany(Favorite::class);
    }
}
