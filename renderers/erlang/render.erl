#!/usr/bin/env escript
%% render.erl

tier(V) when V < 20 -> {128,128,128};
tier(V) when V < 35 -> {200,60,60};
tier(V) when V < 50 -> {220,140,40};
tier(V) when V < 65 -> {220,210,60};
tier(V) when V < 80 -> {110,200,90};
tier(V) when V < 92 -> {70,190,210};
tier(_) -> {190,90,220}.

bar_height(V) -> round(V / 100 * 90).

pixel_color(_X, _Y, [], []) -> {13,17,23};
pixel_color(X, Y, [Bx|Xs], [V|Vals]) ->
    H = bar_height(V),
    case X >= Bx andalso X < Bx+30 andalso Y >= 110-H andalso Y < 110 of
        true  -> tier(V);
        false -> pixel_color(X, Y, Xs, Vals)
    end.

main(Args) ->
    Vals = lists:map(fun(S) -> list_to_integer(S) end, lists:sublist(Args, 4)),
    Xs = [20,80,140,200],
    io:format("P3~n240 120~n255~n"),
    lists:foreach(fun(Y) ->
        lists:foreach(fun(X) ->
            {R,G,B} = pixel_color(X, Y, Xs, Vals),
            io:format("~p ~p ~p~n", [R,G,B])
        end, lists:seq(0,239))
    end, lists:seq(0,119)).
