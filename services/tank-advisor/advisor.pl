% advisor.pl — логический движок рекомендаций "чем контрить технику".
%
% Пролог тут не для понту: подбор контр-техники — это классический
% constraint satisfaction поверх базы фактов (класс, уровень, роль,
% слабые места), и декларативная запись правил читается прямо как
% требования гейм-дизайна, а не как if/else-лестница.
%
% Использование:
%   swipl -g main -t halt advisor.pl -- <tank_class> <tier>
% Пример:
%   swipl -g main -t halt advisor.pl -- heavy 8

% ВАЖНО: контейнер по умолчанию в POSIX-локали, из-за чего SWI-Prolog
% читает файл не как UTF-8 и калечит кириллицу. Запускать так:
%   LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl -g main -t halt advisor.pl -- ...
:- initialization(main, main).

% --- База фактов: класс -> сильные и слабые стороны -------------------
strong_against(td, heavy).       % ПТ хорошо режут тяжей в лоб
strong_against(heavy, medium).   % ТТ давят СТ бронёй и уроном
strong_against(medium, light).   % СТ добивают ЛТ мобильностью+уроном
strong_against(light, td).       % ЛТ засвечивают и уводят из-под ПТ
strong_against(arty, heavy).     % САУ штрафует тяжей за низкую мобильность
strong_against(heavy, td).       % ТТ давят слабо бронированные ПТ на ближней

weak_to(X, Y) :- strong_against(Y, X).

% --- Рекомендация по классу и уровню -----------------------------------
counter_role(Class, Counters) :-
    findall(C, strong_against(C, Class), Counters).

tier_advice(Tier, low_tier)  :- Tier =< 4.
tier_advice(Tier, mid_tier)  :- Tier > 4, Tier =< 7.
tier_advice(Tier, high_tier) :- Tier > 7.

tactic(low_tier,  'решает урон в HP-пуле, брать первый попавшийся урон').
tactic(mid_tier,  'решают позиция и разведка, не суйся без засвета').
tactic(high_tier, 'решают пробитие и альфа-урон, смотри слабые зоны брони').

format_list([]) :- !.
format_list([H|T]) :-
    format('  - ~w~n', [H]),
    format_list(T).

main(Argv) :-
    ( Argv = [ClassAtom, TierAtom] ->
        atom_string(Class, ClassAtom),
        atom_number(TierAtom, Tier),
        ( counter_role(Class, Counters), Counters \= [] ->
            format('Контрят класс "~w":~n', [Class]),
            format_list(Counters)
        ; format('Для класса "~w" известных прямых контр нет в базе.~n', [Class])
        ),
        ( tier_advice(Tier, Bucket), tactic(Bucket, Advice) ->
            format('Уровень ~w: ~w~n', [Tier, Advice])
        ; format('Не удалось определить категорию по уровню ~w~n', [Tier])
        )
    ; format(user_error, 'usage: advisor.pl -- <class: heavy|medium|light|td|arty> <tier: 1-10>~n', []),
      halt(1)
    ).
