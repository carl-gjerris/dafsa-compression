:- use_module(library(lists)).

:- dynamic(register/2).
:- dynamic(statemap/2).
:- dynamic(transition/3).
:- dynamic(final/1).

% just for fun.
sort_by_key(Els, Els0) :-
    list_to_assoc(Els, Intm),
    assoc_to_list(Intm, Els0).


state(start).
state(Q) :- transition(_, _, Q).

equiv_trans(A-S0, A-S1) :- equiv(S0, S1).

equiv(P, Q) :-
    transitions(P, Pt0),
    transitions(Q, Qt0),
    sort_by_key(Pt0, Pt), sort_by_key(Qt0, Qt),
    maplist(equiv_trans, Pt, Qt).

map(_, []).
map(P, [Hd | Tl]) :- call(P, Hd), map(P, Tl).

transitions(Q, Trans) :-
    findall(S-Tn, transition(Q, S, Tn), Bg),
    sort(Bg, Trans).

signature(Q, Sig) :-
    transitions(Q, Trans),
    (final(Q), Sig = [emp | Trans], !; Sig = Trans).


aux(Q, L-S) :- 
    ( \+ statemap(S, _), minimize(S), ! ; true ),
    statemap(S, Sn),
    retract(transition(Q, L, S)),
    assertz(transition(Q, L, Sn)).

minimize(Q) :-
    transitions(Q, Trans),
    (map(aux(Q), Trans), !; true),
    signature(Q, Sig),
    (
        register(Sig, St),
        write(Sig), write(' '), write(St), nl,
        assertz(statemap(Q, St)),
        retractall(transition(Q, _, _)), !
    ;
        assertz(register(Sig, Q)),
        assertz(statemap(Q, Q))
    ).

accepts(Q, []) :- final(Q).
accepts(Q, [Hd|Tl]) :- transition(Q, Hd, Q0), accepts(Q0, Tl).

%gq(Q) :- gensym(q, Q).
%works with scryer too.
:- dynamic(counter/1).
counter(0).
gq(Q) :-
    counter(X), Y is X + 1,
    retract(counter(X)), assertz(counter(Y)),
    number_chars(Y, Cs), atom_chars(At, Cs),
    atom_concat(q, At, Q).

insert_trie(Q, []) :-
    assertz(final(Q)).

insert_trie(Q, [Hd | Tl]) :-
    (
        transition(Q, Hd, Qnext),
        insert_trie(Qnext, Tl), !
    ;
        gq(Qnew), 
        assertz(transition(Q, Hd, Qnew)),
        insert_trie(Qnew, Tl)
    ).

