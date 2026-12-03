<?php

declare(strict_types=1);

namespace App\Greeting\Domain;

enum Language: string
{
    case English = 'en';
    case German = 'de';

    public static function default(): self
    {
        return self::English;
    }

    /** Case-insensitive lookup; null when unsupported. */
    public static function fromCode(string $code): ?self
    {
        return self::tryFrom(strtolower($code));
    }

    /** @return list<string> */
    public static function codes(): array
    {
        return array_map(static fn (self $language): string => $language->value, self::cases());
    }

    public function greeting(PartOfDay $partOfDay, string $name): string
    {
        return sprintf('%s, %s!', $this->phrase($partOfDay), $name);
    }

    private function phrase(PartOfDay $partOfDay): string
    {
        return match ($this) {
            self::English => match ($partOfDay) {
                PartOfDay::Morning => 'Good morning',
                PartOfDay::Afternoon => 'Good afternoon',
                PartOfDay::Evening => 'Good evening',
            },
            self::German => match ($partOfDay) {
                PartOfDay::Morning => 'Guten Morgen',
                PartOfDay::Afternoon => 'Guten Tag',
                PartOfDay::Evening => 'Guten Abend',
            },
        };
    }
}
