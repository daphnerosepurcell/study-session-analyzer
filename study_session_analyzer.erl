-module(study_session_analyzer).

-export([start/0]).

start() ->
    Sessions = [
        {"Math", 45, true},
        {"Erlang", 30, true},
        {"Database", 60, false},
        {"JavaScript", 25, true},
        {"Math", 75, false}
    ],

    io:format("~nMy Study Session Program~n"),
    show_menu(Sessions).


show_menu(Sessions) ->
    io:format("~nMenu options~n"),
    io:format("1 - See all study sessions~n"),
    io:format("2 - See total study time~n"),
    io:format("3 - Search for a subject~n"),
    io:format("4 - Show short, medium, or long~n"),
    io:format("5 - Quit~n"),

    Answer = string:trim(io:get_line("Enter a number: ")),

    menu_choice(Answer, Sessions).

% pattern matching to decide which item to run
menu_choice("1", Sessions) ->
    io:format("~nHere are the sessions:~n"),
    print_all_sessions(Sessions),
    show_menu(Sessions);

menu_choice("2", Sessions) ->
    show_study_info(Sessions),
    show_menu(Sessions);

menu_choice("3", Sessions) ->
    search_for_subject(Sessions),
    show_menu(Sessions);

menu_choice("4", Sessions) ->
    show_session_sizes(Sessions),
    show_menu(Sessions);

menu_choice("5", _Sessions) ->
    io:format("Bye!~n");

menu_choice(_, Sessions) ->
    io:format("I did not understand that choice.~n"),
    show_menu(Sessions).


% Prints each session one at a time
print_all_sessions([]) ->
    ok;

print_all_sessions([{Subject, Minutes, Completed} | Rest]) ->
    Words = completed_words(Completed),

    io:format(
        "~s, ~p minutes, ~s~n",
        [Subject, Minutes, Words]
    ),

    print_all_sessions(Rest).


completed_words(true) ->
    "completed";

completed_words(false) ->
    "not completed".


show_study_info(Sessions) ->
    TotalMinutes = add_minutes(Sessions),
    NumberOfSessions = count_items(Sessions),
    Average = average_minutes(TotalMinutes, NumberOfSessions),
    Finished = how_many_completed(Sessions),

    io:format("~nStudy information~n"),
    io:format("Total minutes: ~p~n", [TotalMinutes]),
    io:format("Number of sessions: ~p~n", [NumberOfSessions]),
    io:format("Average minutes: ~.2f~n", [Average]),
    io:format("Completed sessions: ~p~n", [Finished]).


%adds together the minutes from the list

add_minutes(Sessions) ->
    lists:foldl(
        fun({_Subject, Minutes, _Completed}, TotalSoFar) ->
            TotalSoFar + Minutes
        end,
        0,
        Sessions
    ).

% counts how many are in the  list
count_items([]) ->
    0;

count_items([_OneThing | Rest]) ->
    1 + count_items(Rest).


average_minutes(_Total, 0) ->
    0.0;

average_minutes(Total, NumberOfSessions) ->
    Total / NumberOfSessions.

% Filters the list so only completed stuff remain
how_many_completed(Sessions) ->
    FinishedSessions =
        lists:filter(
            fun({_Subject, _Minutes, Completed}) ->
                Completed == true
            end,
            Sessions
        ),

    count_items(FinishedSessions).


search_for_subject(Sessions) ->
    SearchWord = string:trim(
        io:get_line("Type the subject name: ")
    ),

    FoundSessions =
        lists:filter(
            fun({Subject, _Minutes, _Completed}) ->
                string:lowercase(Subject) ==
                    string:lowercase(SearchWord)
            end,
            Sessions
        ),

    case FoundSessions of
        [] ->
            io:format("I could not find that subject.~n");

        _ ->
            io:format("~nI found these sessions:~n"),
            print_all_sessions(FoundSessions)
    end.


show_session_sizes(Sessions) ->
    SessionSizes =
        lists:map(
            fun({Subject, Minutes, _Completed}) ->
                {Subject, Minutes, size_name(Minutes)}
            end,
            Sessions
        ),

    io:format("~nSession sizes~n"),
    print_session_sizes(SessionSizes).

%random sizes

size_name(Minutes) when Minutes < 30 ->
    "short";

size_name(Minutes) when Minutes =< 60 ->
    "medium";

size_name(Minutes) when Minutes > 60 ->
    "long".


print_session_sizes([]) ->
    ok;

print_session_sizes([{Subject, Minutes, Size} | Rest]) ->
    io:format(
        "~s was ~p minutes, so it was ~s.~n",
        [Subject, Minutes, Size]
    ),

    print_session_sizes(Rest).
