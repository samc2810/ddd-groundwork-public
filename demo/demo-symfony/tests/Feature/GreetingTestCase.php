<?php

declare(strict_types=1);

namespace App\Tests\Feature;

use Symfony\Bundle\FrameworkBundle\KernelBrowser;
use Symfony\Bundle\FrameworkBundle\Test\WebTestCase;
use Symfony\Component\Clock\MockClock;

abstract class GreetingTestCase extends WebTestCase
{
    /** Sends GET /api/greeting at a fixed time and returns the status and decoded JSON body. */
    protected function greeting(string $time, string $query): array
    {
        static::ensureKernelShutdown();
        $client = static::createClient();
        $this->freezeTime($client, $time);
        $client->request('GET', '/api/greeting' . $query);

        return [
            $client->getResponse()->getStatusCode(),
            json_decode($client->getResponse()->getContent(), true, 512, JSON_THROW_ON_ERROR),
        ];
    }

    private function freezeTime(KernelBrowser $client, string $time): void
    {
        $client->getContainer()->set('clock', new MockClock('2026-01-15 ' . $time));
    }
}
