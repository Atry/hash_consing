%   Fixture of test/hash_consing.plt: a tabled weak head of the λ-calculus
%   written in higher-order abstract syntax, a Prolog variable standing for
%   each bound variable. `abstraction/2` binds the variable at its first
%   argument, so a closed term is interned by variant, and α-equivalent
%   terms are one Id; an open body stays a plain term inside the layer of
%   its abstraction.
:- module(binders, [reduced/2, substituted/3, combined/3, instantiated/3, instance/3]).
:- use_module(library(hash_consing), []).
:- hash_consing:rewritten([abstraction(_, _), combination(_, _)],
                          [binders([abstraction(binder, _)])]).

%   Refused: another directive that gives a variant constructor other
%   binder positions, and one that lists a variant constructor without
%   the option.
:- hash_consing:rewritten([abstraction(_, _)], [binders([abstraction(_, binder)])]).
:- hash_consing:rewritten([combination(_, _)]).

:- table reduced/2.
:- table instantiated/3.

%   reduced(+Term, -Value): the weak head of the closed Term, by name. The
%   calls of reduced/2 normalize their arguments, so the instance a β step
%   leaves plain is represented again before it is a key.
reduced(abstraction(Variable, Body), abstraction(Variable, Body)).
reduced(combination(Function, Argument), Value) :-
    reduced(Function, Abstraction),
    substituted(Abstraction, Argument, Instance),
    reduced(Instance, Value).

%   substituted(+Abstraction, +Argument, -Instance): the head reads the
%   abstraction's layer, a fresh copy, and binds its variable to Argument;
%   the body of the copy is the instance.
substituted(abstraction(Argument, Body), Argument, Body).

%   combined(+Function, +Argument, -Combination): a body goal that builds an
%   instance, closed when both arguments are.
combined(Function, Argument, Combination) :-
    Combination = combination(Function, Argument).

%   instantiated(+Abstraction, +Argument, -Instance): a tabled β step whose
%   answer is the instance as the step leaves it, a plain term when the body
%   was open, which the table keeps as it is.
instantiated(Abstraction, Argument, Instance) :-
    substituted(Abstraction, Argument, Instance).

%   instance(+Abstraction, +Argument, -Instance): a caller in this file, to
%   which the answer of instantiated/3 returns normalized.
instance(Abstraction, Argument, Instance) :-
    instantiated(Abstraction, Argument, Instance).
