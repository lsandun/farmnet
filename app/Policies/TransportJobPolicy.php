<?php

namespace App\Policies;

use App\Models\TransportJob;
use App\Models\User;

class TransportJobPolicy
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
    public function view(User $user, TransportJob $transportJob): bool
    {
        return $user->id === $transportJob->transporter_id ||
            $user->id === $transportJob->order->farmer_id ||
            $user->id === $transportJob->order->buyer_id;
    }

    /**
     * Determine whether the user can create models.
     */
    public function create(User $user): bool
    {
        return true; // Any authenticated user (farmer/buyer) can potentially book, logic handled in controller
    }

    /**
     * Determine whether the user can update the model.
     */
    public function update(User $user, TransportJob $transportJob): bool
    {
        return $user->id === $transportJob->transporter_id; // Usually transporter updates status
    }

    /**
     * Determine whether the user can delete the model.
     */
    public function delete(User $user, TransportJob $transportJob): bool
    {
        return false;
    }
}
