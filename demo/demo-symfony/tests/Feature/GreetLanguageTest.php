<?php

declare(strict_types=1);

namespace App\Tests\Feature;

use PHPUnit\Framework\Attributes\TestDox;

final class GreetLanguageTest extends GreetingTestCase
{
    #[TestDox('German morning greeting')]
    public function testGermanMorning(): void
    {
        $this->assertGreeting('09:00:00', '?name=Ada&lang=de', 'Guten Morgen, Ada!');
    }

    #[TestDox('German afternoon greeting')]
    public function testGermanAfternoon(): void
    {
        $this->assertGreeting('14:30:00', '?name=Ada&lang=de', 'Guten Tag, Ada!');
    }

    #[TestDox('German evening greeting')]
    public function testGermanEvening(): void
    {
        $this->assertGreeting('20:00:00', '?name=Ada&lang=de', 'Guten Abend, Ada!');
    }

    #[TestDox('Language defaults to English')]
    public function testDefaultsToEnglish(): void
    {
        $this->assertGreeting('09:00:00', '?name=Ada', 'Good morning, Ada!');
    }

    #[TestDox('Language is case-insensitive')]
    public function testCaseInsensitive(): void
    {
        $this->assertGreeting('09:00:00', '?name=Ada&lang=DE', 'Guten Morgen, Ada!');
    }

    #[TestDox('Unsupported language is rejected')]
    public function testUnsupportedLanguage(): void
    {
        [$status, $body] = $this->greeting('09:00:00', '?name=Ada&lang=fr');
        $this->assertSame(400, $status);
        $this->assertSame(['error' => 'lang must be one of: en, de'], $body);
    }

    #[TestDox('Regional language variant is rejected')]
    public function testRegionalVariant(): void
    {
        [$status, $body] = $this->greeting('09:00:00', '?name=Ada&lang=de-AT');
        $this->assertSame(400, $status);
        $this->assertSame(['error' => 'lang must be one of: en, de'], $body);
    }

    #[TestDox('Name error is reported before the language error')]
    public function testNameErrorFirst(): void
    {
        [$status, $body] = $this->greeting('09:00:00', '?name=&lang=fr');
        $this->assertSame(400, $status);
        $this->assertSame(['error' => 'name is required'], $body);
    }

    private function assertGreeting(string $time, string $query, string $expected): void
    {
        [$status, $body] = $this->greeting($time, $query);
        $this->assertSame(200, $status);
        $this->assertSame(['greeting' => $expected], $body);
    }
}
