<?php

namespace App\Policies;

use App\Models\Bid;
use App\Models\User;
use Illuminate\Auth\Access\Response;

class BidPolicy
{
    /**
     * Determine whether the user can view any models.
     */
    public function viewAny(User $user): bool
    {
        return true;
    }

    /**
     * Determine whether the user can view the model.
     */
    public function view(User $user, Bid $bid): bool
    {
        return $user->id === $bid->buyer_id || $user->id === $bid->listing->farmer_id;
    }

    /**
     * Determine whether the user can create models.
     */
    public function create(User $user): bool
    {
        return $user->role === 'buyer';
    }

    /**
     * Determine whether the user can update the model.
     */
    public function update(User $user, Bid $bid): bool
    {
        // Farmer (Listing Owner) can accept or reject
        if ($user->id === $bid->listing->farmer_id) {
            return true;
        }

        // Buyer (Bidder) can cancel
        if ($user->id === $bid->buyer_id) {
            return true;
        }

        return false;
    }

    /**
     * Determine whether the user can delete the model.
     */
    public function delete(User $user, Bid $bid): bool
    {
        return $user->id === $bid->buyer_id; // Only buyer can delete their pending bid? Or maybe not allowed. 
        // User didn't specify delete, so I'll leave it restricted or basic.
        // Let's stick to update for status changes.
    }
}
