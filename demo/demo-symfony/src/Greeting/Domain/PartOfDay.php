<?php

declare(strict_types=1);

namespace App\Greeting\Domain;

enum PartOfDay: string
{
    case Morning = 'morning';
    case Afternoon = 'afternoon';
    case Evening = 'evening';

    /** Morning 05:00-11:59, afternoon 12:00-17:59, evening 18:00-04:59. */
    public static function fromHour(int $hour): self
    {
        return match (true) {
            $hour >= 5 && $hour < 12 => self::Morning,
            $hour >= 12 && $hour < 18 => self::Afternoon,
            default => self::Evening,
        };
    }
}
