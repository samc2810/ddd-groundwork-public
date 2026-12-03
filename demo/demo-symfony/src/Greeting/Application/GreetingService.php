<?php

declare(strict_types=1);

namespace App\Greeting\Application;

use App\Greeting\Domain\Language;
use App\Greeting\Domain\PartOfDay;
use Psr\Clock\ClockInterface;

final class GreetingService
{
    private const MAX_NAME_LENGTH = 50;

    public function __construct(private readonly ClockInterface $clock)
    {
    }

    /** @throws InvalidRequest */
    public function greet(?string $name, ?string $languageCode): string
    {
        if ($name === null || trim($name) === '') {
            throw new InvalidRequest('name is required');
        }

        if (mb_strlen($name) > self::MAX_NAME_LENGTH) {
            throw new InvalidRequest(sprintf('name must be at most %d characters', self::MAX_NAME_LENGTH));
        }

        $language = $languageCode === null ? Language::default() : Language::fromCode($languageCode);

        if ($language === null) {
            throw new InvalidRequest(sprintf('lang must be one of: %s', implode(', ', Language::codes())));
        }

        $partOfDay = PartOfDay::fromHour((int) $this->clock->now()->format('G'));

        return $language->greeting($partOfDay, $name);
    }
}
