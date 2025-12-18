<?php

namespace Tests\Feature;

use Tests\TestCase;

class SimpleTest extends TestCase
{
    use \Illuminate\Foundation\Testing\RefreshDatabase;

    public function test_basic_assertion()
    {
        try {
            $job = \App\Models\TransportJob::factory()->create();
        } catch (\Throwable $e) {
            file_put_contents('error_log.txt', $e->getMessage());
            throw $e;
        }
        $this->assertTrue(true);
    }
}
