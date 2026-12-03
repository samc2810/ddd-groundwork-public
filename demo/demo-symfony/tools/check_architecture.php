<?php

declare(strict_types=1);

// Static ADL checks (docs/architecture.adl.md): ARCH-01, ARCH-02, STD-02, STD-03, SOLID-05 + traceability
// (scenario <-> test, business rule / edge case <-> scenario, static rule <-> check).
// Regex-based, no dependencies. Exit code 1 on any violation.

$root = dirname(__DIR__);
$violations = [];

$fail = static function (string $rule, string $file, string $message) use (&$violations, $root): void {
    $violations[] = sprintf('[%s] %s: %s', $rule, str_replace($root . '/', '', $file), $message);
};

$phpFiles = static function (string $dir): array {
    if (!is_dir($dir)) {
        return [];
    }
    $it = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($dir, FilesystemIterator::SKIP_DOTS));
    $files = [];
    foreach ($it as $f) {
        if ($f->getExtension() === 'php') {
            $files[] = $f->getPathname();
        }
    }
    sort($files);

    return $files;
};

// Strip comments so that a comment mentioning a forbidden call does not trip a rule.
$code = static function (string $file): string {
    $out = '';
    foreach (token_get_all((string) file_get_contents($file)) as $t) {
        if (is_array($t) && in_array($t[0], [T_COMMENT, T_DOC_COMMENT], true)) {
            continue;
        }
        $out .= is_array($t) ? $t[1] : $t;
    }

    return $out;
};

foreach ($phpFiles($root . '/src') as $file) {
    $src = $code($file);
    $rel = substr($file, strlen($root . '/src/'));

    // STD-02: PSR-4 namespace/class name matches path, one class per file.
    $expectedNs = 'App' . (dirname($rel) === '.' ? '' : '\\' . str_replace('/', '\\', dirname($rel)));
    $class = basename($rel, '.php');
    if (!preg_match('/^namespace\s+([^;]+);/m', $src, $m) || $m[1] !== $expectedNs) {
        $fail('STD-02', $file, "namespace must be {$expectedNs}");
    }
    $declared = preg_match_all('/^(?:final\s+|abstract\s+|readonly\s+)*(?:class|interface|trait|enum)\s+(\w+)/m', $src, $d) ? $d[1] : [];
    if ($declared !== [$class]) {
        $fail('STD-02', $file, "must declare exactly one type named {$class}");
    }

    // STD-03: time only through ClockInterface.
    if (preg_match('/new\s+\\\\?(DateTime|DateTimeImmutable)\b|(?<![\w>:$])(date|time|now|gmdate|microtime)\s*\(/', $src, $m)) {
        $fail('STD-03', $file, "forbidden time access `{$m[0]}`; inject Psr\\Clock\\ClockInterface");
    }

    // SOLID-05: no service locator.
    if (preg_match('/ContainerInterface|->container->get\(|\$this->get\(/', $src)) {
        $fail('SOLID-05', $file, 'no ContainerInterface or service locator; use constructor injection');
    }

    // ARCH-01: controllers.
    if (str_starts_with($rel, 'Controller/')) {
        if (!preg_match('/^final\s+class\s+\w+Controller\b/m', $src)) {
            $fail('ARCH-01', $file, 'controllers must be final and end in Controller');
        }
        if (preg_match('/^use\s+App\\\\Greeting\\\\Domain\\\\/m', $src)) {
            $fail('ARCH-01', $file, 'controllers must not import App\\Greeting\\Domain\\*');
        }
        if (!str_contains($src, 'GreetingService')) {
            $fail('ARCH-01', $file, 'controllers must call App\\Greeting\\Application\\GreetingService');
        }
    }

    // ARCH-02: framework-free domain.
    if (str_starts_with($rel, 'Greeting/Domain/') && preg_match('/^use\s+Symfony\\\\/m', $src)) {
        $fail('ARCH-02', $file, 'domain must not import Symfony\\*');
    }
}

// Traceability: every feature scenario has exactly one TestDox test, and vice versa.
$scenarios = [];
foreach (glob($root . '/docs/*/*/examples.md') ?: [] as $file) {
    preg_match_all('/^## (.+)$/m', (string) file_get_contents($file), $m);
    foreach ($m[1] as $h) {
        $scenarios[] = trim($h);
    }
}
$tests = [];
foreach ($phpFiles($root . '/tests/Feature') as $file) {
    preg_match_all("/#\[TestDox\('([^']+)'\)\]/", (string) file_get_contents($file), $m);
    array_push($tests, ...$m[1]);
}
foreach (array_count_values($scenarios) as $h => $n) {
    $count = count(array_keys($tests, $h, true));
    if ($n > 1) {
        $fail('TRACE', 'docs', "scenario heading \"{$h}\" is not unique");
    }
    if ($count !== 1) {
        $fail('TRACE', 'tests/Feature', "scenario \"{$h}\" needs exactly one test, found {$count}");
    }
}
foreach (array_unique($tests) as $t) {
    if (!in_array($t, $scenarios, true)) {
        $fail('TRACE', 'tests/Feature', "test \"{$t}\" matches no scenario heading");
    }
}

// Traceability: every business rule (BR-nn) and edge case (EC-nn) of a feature is cited by a scenario, and vice versa.
preg_match_all('/^\| ([A-Z]+-\d+) \|/m', (string) file_get_contents($root . '/docs/architecture.adl.md'), $m);
$adlIds = $m[1];
foreach (glob($root . '/docs/*/*/examples.md') ?: [] as $file) {
    $description = dirname($file) . '/description.md';
    preg_match_all(
        '/^\s*[-*]\s+\*\*((?:BR|EC)-\d{2})\*\*\s*(\((?:open|no scenario:)[^)]*\))?/m',
        is_file($description) ? (string) file_get_contents($description) : '',
        $m,
        PREG_SET_ORDER,
    );
    $defined = [];
    foreach ($m as $rule) {
        if (isset($defined[$rule[1]])) {
            $fail('TRACE', $description, "{$rule[1]} is defined more than once");
        }
        $defined[$rule[1]] = ($rule[2] ?? '') !== ''; // true = exempt from needing a scenario
    }
    $cited = [];
    foreach (preg_split('/^## /m', (string) file_get_contents($file)) ?: [] as $i => $section) {
        if ($i === 0) {
            continue; // text before the first scenario
        }
        $heading = trim(strtok($section, "\n") ?: '');
        $ids = preg_match('/^Covers:(.*)$/m', $section, $c) && preg_match_all('/\b[A-Z]{2,5}-\d{2}\b/', $c[1], $found)
            ? $found[0]
            : [];
        if ($ids === []) {
            $fail('TRACE', $file, "scenario \"{$heading}\" has no Covers: line naming a rule or edge case");
        }
        foreach ($ids as $id) {
            $cited[$id] = true;
            if (!isset($defined[$id]) && !in_array($id, $adlIds, true)) {
                $fail('TRACE', $file, "scenario \"{$heading}\" cites {$id}, which is not defined in description.md or the ADL");
            }
        }
    }
    foreach ($defined as $id => $exempt) {
        if (!$exempt && !isset($cited[$id])) {
            $fail('TRACE', $description, "{$id} has no scenario citing it (add one, or mark it (open) or (no scenario: reason))");
        }
    }
}

// Traceability: every static rule in the ADL has a check in this script.
preg_match_all('/^\| ([A-Z]+-\d+) \|.*\| static \|/m', (string) file_get_contents($root . '/docs/architecture.adl.md'), $m);
foreach ($m[1] as $id) {
    if ($id !== 'STD-01' && !str_contains((string) file_get_contents(__FILE__), "'{$id}'")) {
        $fail($id, 'tools/check_architecture.php', 'static rule has no check in this script');
    }
}

if ($violations !== []) {
    fwrite(STDERR, implode("\n", $violations) . "\n");
    exit(1);
}
echo "Architecture check passed.\n";
