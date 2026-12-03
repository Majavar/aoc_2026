:- initialization(main, main).
:- dynamic tree/2.

filename([], 'example').
filename([F], F).

main :-
    current_prolog_flag(argv, Arg),
    filename(Arg, F),
    read_file_to_string(F, S, []),
    split_string(S, "\n", "\r\n", M),
    retractall(tree(_, _)),
    forall(cell(X, Y, M, "#"), assertz(tree(X, Y))),
    part1,
    part2.


cell(X, Y, M, C) :-
    nth0(Y, M, Row),
    sub_string(Row, X, 1, _, C).

part1 :-
    findall((X1, Y1, X2, Y2), (
        tree(X1, Y1),
        tree(X2, Y1),
        X1 < X2,
        Y2 is Y1 + (X2 - X1),
        tree(X1, Y2),
        tree(X2, Y2)
    ), SquaresList),
    length(SquaresList, Count),
    format("Part 1: ~d~n", [Count]).

part2 :-
    findall((X1, Y1, X2, Y2), (
        tree(X1, Y1),
        tree(X2, Y2),
        Dx is X2 - X1,
        Dy is Y2 - Y1,
        Dx > 0,
        Dy >= 0,
        X3 is X2 - Dy,
        Y3 is Y2 + Dx,
        tree(X3, Y3),
        X4 is X3 - Dx,
        Y4 is Y3 - Dy,
        tree(X4, Y4)
    ), SquaresList),
    length(SquaresList, Count),
    format("Part 2: ~d~n", [Count]).
