<?php

declare(strict_types=1);

namespace App\Tests\Feature;

use PHPUnit\Framework\Attributes\TestDox;

final class GreetByTimeTest extends GreetingTestCase
{
    #[TestDox('Morning greeting')]
    public function testMorning(): void
    {
        $this->assertGreeting('09:00:00', '?name=Ada', 'Good morning, Ada!');
    }

    #[TestDox('Afternoon greeting')]
    public function testAfternoon(): void
    {
        $this->assertGreeting('14:30:00', '?name=Ada', 'Good afternoon, Ada!');
    }

    #[TestDox('Evening greeting')]
    public function testEvening(): void
    {
        $this->assertGreeting('20:00:00', '?name=Ada', 'Good evening, Ada!');
    }

    #[TestDox('Missing name is rejected')]
    public function testMissingName(): void
    {
        foreach (['', '?name=', '?name=%20%20'] as $query) {
            [$status, $body] = $this->greeting('09:00:00', $query);
            $this->assertSame(400, $status);
            $this->assertSame(['error' => 'name is required'], $body);
        }
    }

    #[TestDox('Too long name is rejected')]
    public function testTooLongName(): void
    {
        [$status, $body] = $this->greeting('09:00:00', '?name=' . str_repeat('a', 51));
        $this->assertSame(400, $status);
        $this->assertSame(['error' => 'name must be at most 50 characters'], $body);
    }

    #[TestDox('Part-of-day boundaries belong to the later part')]
    public function testBoundaries(): void
    {
        $expected = [
            '04:59:59' => 'Good evening',
            '05:00:00' => 'Good morning',
            '11:59:59' => 'Good morning',
            '12:00:00' => 'Good afternoon',
            '17:59:59' => 'Good afternoon',
            '18:00:00' => 'Good evening',
        ];
        foreach ($expected as $time => $phrase) {
            $this->assertGreeting($time, '?name=Ada', $phrase . ', Ada!');
        }
    }

    #[TestDox('A name of exactly 50 characters is accepted')]
    public function testNameOfMaximumLength(): void
    {
        $name = str_repeat('a', 50);
        $this->assertGreeting('09:00:00', '?name=' . $name, 'Good morning, ' . $name . '!');
    }

    private function assertGreeting(string $time, string $query, string $expected): void
    {
        [$status, $body] = $this->greeting($time, $query);
        $this->assertSame(200, $status);
        $this->assertSame(['greeting' => $expected], $body);
    }
}
