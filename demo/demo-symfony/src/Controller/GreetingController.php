<?php

declare(strict_types=1);

namespace App\Controller;

use App\Greeting\Application\GreetingService;
use App\Greeting\Application\InvalidRequest;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\Routing\Attribute\Route;

final class GreetingController
{
    public function __construct(private readonly GreetingService $greetings)
    {
    }

    #[Route('/api/greeting', name: 'greeting', methods: ['GET'])]
    public function __invoke(Request $request): JsonResponse
    {
        try {
            $greeting = $this->greetings->greet(
                $request->query->get('name'),
                $request->query->get('lang'),
            );
        } catch (InvalidRequest $e) {
            return new JsonResponse(['error' => $e->getMessage()], JsonResponse::HTTP_BAD_REQUEST);
        }

        return new JsonResponse(['greeting' => $greeting]);
    }
}
