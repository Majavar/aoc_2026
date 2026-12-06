sub octal(Int $value is copy --> Int) {
    my $octal = 0;
    my $multiplier = 1;
    while $value > 0 {
        $octal += ($value mod 8) * $multiplier;
        $value = $value div 8;
        $multiplier *= 10;
    }
    $octal
}

sub replace(Int $value is copy, Int $from, Int $to --> Int) {
    my $result = 0;
    my $multiplier = 1;
    while $value > 0 {
        my $digit = $value mod 10;
        if $digit == $from {
            $digit = $to;
        }
        $result += $digit * $multiplier;
        $value = $value div 10;
        $multiplier *= 10;
    }
    if $result == 0 && $from == 0 {
        $to
    } else {
        $result
    }
}

sub apply-button(Int $value, Str $action --> Int) {
    given $action {
        when /^ '[' $<val>=\d+ ']' $/ { $value * 10 + $<val> }
        when /^ '[*' $<val>=\d+ ']' $/ { $value * $<val> }
        when /^ '[/' $<val>=\d+ ']' $/ { $value div $<val> }
        when /^ '[' $<from>=\d '->' $<to>=\d ']' $/ { replace($value, $<from>.Int, $<to>.Int) }
        when '[oct]' { octal($value) }
        when '[bksp]' { $value div 10}
    }
}

sub apply(@actions --> Int) {
    my $value = 0;
    for @actions -> $action {
        $value = apply-button($value, $action);
    }
    $value
}

sub MAIN($input-file = 'example') {
    my @buttons = $input-file.IO.lines.split(" ");

    my @all_combinations = [],;
    my @current_combinations = [],;
    for 1..3 -> $i {
        my @new_combinations;

        for @buttons -> $button {
            for @current_combinations -> $combination {
                my @next = |$combination, $button;
                @all_combinations.push: @next;
                @new_combinations.push: @next;
            }
        }

        @current_combinations = @new_combinations;
    }

    say "Part 1: " ~ @all_combinations.map(&apply).sort.unique.reduce(* + *);

    my int @visited[10000];
    my @unvisited = 0,;

    @visited[0] = 1;

    while @unvisited {
        my $cur = @unvisited.pop;
        for @buttons -> $button {
            my $next = apply-button($cur, $button);
            if $next < 10000 && !@visited[$next] {
                @visited[$next] = 1;
                @unvisited.push: $next;
            }
        }
    }

    say "Part 2: " ~ (^10000).grep({ @visited[$_] }).sum;
}