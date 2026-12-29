% ESCAPE ROOM - ROOM 1

:- discontiguous item_location/2, is_tool/1, puzzle_piece/1, perform_action/2.


% 1. DYNAMIC PREDICATES (COMMON)

:- dynamic inventory/1.
:- dynamic revealed/1.
:- dynamic opened/1.
:- dynamic solved/1.
:- dynamic placed_pieces/1.


% 2. RESET GAME (COMMON)

reset_game :-
    retractall(inventory(_)),
    retractall(revealed(_)),
    retractall(opened(_)),
    retractall(solved(_)),
    retractall(placed_pieces(_)),
    assertz(inventory([])),
    assertz(revealed([])),
    assertz(opened([])),
    assertz(solved([])),
    assertz(placed_pieces([])).

% 3. RECURSION (COMMON)

% Search for an item in a list
search_list(Item, [Item|_]).

search_list(Item, [_|Tail]) :-
    search_list(Item, Tail).


% Count list elements
count_list([], 0).

count_list([_|Tail], Count) :-
    count_list(Tail, Result),
    Count is Result + 1.


% Add an item to a list
add_to_list(Item, [], [Item]).

add_to_list(Item, [Head|Tail], [Head|NewTail]) :-
    add_to_list(Item, Tail, NewTail).


% 4. CHECKING GAME STATE (COMMON)

has_item(Item) :-
    inventory(List),
    search_list(Item, List).


is_revealed(Object) :-
    revealed(List),
    search_list(Object, List).


is_opened(Object) :-
    opened(List),
    search_list(Object, List).


is_solved(Puzzle) :-
    solved(List),
    search_list(Puzzle, List).

% 5. UPDATING GAME STATE (COMMON)

add_item(Item) :-
    inventory(List),
    (
        search_list(Item, List)
        ->
        true
        ;
        add_to_list(Item, List, NewList),
        retractall(inventory(_)),
        assertz(inventory(NewList))
    ).


reveal(Object) :-
    (
        is_revealed(Object)
        ->
        true
        ;
        revealed(List),
        add_to_list(Object, List, NewList),
        retractall(revealed(_)),
        assertz(revealed(NewList))
    ).


open_object(Object) :-
    (
        is_opened(Object)
        ->
        true
        ;
        opened(List),
        add_to_list(Object, List, NewList),
        retractall(opened(_)),
        assertz(opened(NewList))
    ).


mark_solved(Puzzle) :-
    (
        is_solved(Puzzle)
        ->
        true
        ;
        solved(List),
        add_to_list(Puzzle, List, NewList),
        retractall(solved(_)),
        assertz(solved(NewList))
    ).



% 6. SHOW INVENTORY (COMMON)

show_inventory(List) :-
    inventory(List).



% 7. SHOW PUZZLE STATUS

puzzle_status(Status) :-
    (
        is_solved(puzzle1)
        ->
        Status = completed
        ;
        Status = in_progress
    ).


% ==========================================
% PUZZLE 1: FIRST SEAL PIECE
% ==========================================

% ---------- FACTS ----------

item_location(magnifier, desk_drawer).
item_location(crowbar, behind_red_chair).

is_tool(magnifier).
is_tool(crowbar).

puzzle_piece(seal_piece1).

% ---------- ACTIONS ----------

% Inspect the note
perform_action(inspect_note, Message) :-
    reveal(note),
    Message = 'You found a note on the desk. There is tiny writing in the corner!'.


% Search the desk drawer
perform_action(search_drawer, Message) :-
    is_revealed(note),
    \+ has_item(magnifier),
    open_object(desk_drawer),
    add_item(magnifier),
    Message = 'You searched the desk drawer and found a magnifier!'.


perform_action(search_drawer, Message) :-
    has_item(magnifier),
    Message = 'The drawer is empty. You already have the magnifier!'.


perform_action(search_drawer, Message) :-
    \+ is_revealed(note),
    Message = 'You should inspect the note first!'.


% Use magnifier on note
perform_action(use_magnifier_on_note, Message) :-
    has_item(magnifier),
    is_revealed(note),
    reveal(cipher),
    Message = 'Using the magnifier, you can read the hidden message and the cipher key!'.


perform_action(use_magnifier_on_note, Message) :-
    \+ has_item(magnifier),
    Message = 'You need a magnifier to read the tiny writing!'.


% Solve the cipher
perform_action(solve_cipher, Message) :-
    is_revealed(cipher),
    \+ is_solved(cipher),
    mark_solved(cipher),
    Message = 'Correct! The message says: UNDER THE RUG!'.


perform_action(solve_cipher, Message) :-
    is_solved(cipher),
    Message = 'You already solved the cipher!'.


perform_action(solve_cipher, Message) :-
    \+ is_revealed(cipher),
    Message = 'You need to use the magnifier on the note first!'.


% Move the rug
perform_action(move_rug, Message) :-
    is_solved(cipher),
    \+ is_opened(rug),
    open_object(rug),
    reveal(floorboard),
    Message = 'You moved the rug and discovered a loose floorboard underneath!'.


perform_action(move_rug, Message) :-
    is_opened(rug),
    Message = 'The rug has already been moved!'.


perform_action(move_rug, Message) :-
    \+ is_solved(cipher),
    Message = 'You need to solve the note puzzle first!'.


% Inspect the floorboard
perform_action(inspect_floorboard, Message) :-
    is_revealed(floorboard),
    reveal(loose_floorboard),
    Message = 'The floorboard is loose! You need a tool to open it.'.


perform_action(inspect_floorboard, Message) :-
    \+ is_revealed(floorboard),
    Message = 'You have not discovered the floorboard yet!'.


% Search behind the red chair
perform_action(search_behind_chair, Message) :-
    is_revealed(loose_floorboard),
    \+ has_item(crowbar),
    add_item(crowbar),
    Message = 'You searched behind the red chair and found a crowbar!'.


perform_action(search_behind_chair, Message) :-
    has_item(crowbar),
    Message = 'You already have the crowbar!'.


perform_action(search_behind_chair, Message) :-
    \+ is_revealed(loose_floorboard),
    Message = 'You should inspect the loose floorboard first!'.


% Use crowbar and collect the first piece
perform_action(use_crowbar_on_floorboard, Message) :-
    has_item(crowbar),
    is_revealed(loose_floorboard),
    \+ is_solved(puzzle1),
    add_item(seal_piece1),
    mark_solved(puzzle1),
    Message = 'Congratulations! You opened the floorboard and found the first seal piece!'.


perform_action(use_crowbar_on_floorboard, Message) :-
    is_solved(puzzle1),
    Message = 'You already collected the first seal piece!'.


perform_action(use_crowbar_on_floorboard, Message) :-
    \+ has_item(crowbar),
    Message = 'You need a crowbar to open the floorboard!'.


perform_action(use_crowbar_on_floorboard, Message) :-
    \+ is_revealed(loose_floorboard),
    Message = 'You have not inspected the loose floorboard yet!'.


% ==========================================
% PUZZLE 2: SECOND SEAL PIECE
% ==========================================

% ---------- FACTS ----------

item_location(book, side_table).
item_location(flashlight, chest).
item_location(screwdriver, clock).
item_location(seal_piece2, mirror).
is_tool(flashlight).
is_tool(screwdriver).
puzzle_piece(seal_piece2).
% Symbols of the chest lock
symbol(sun).
symbol(moon).
symbol(star).
symbol(crown).
symbol(key).

% ---------- RULES ----------

% Take the item that is in a place
collect(Place) :-
    item_location(Item, Place),
    add_item(Item).

can_use(Item) :-
    is_tool(Item),
    has_item(Item).


% Puzzle 2 logic: find the only order that satisfies all clues
somewhere_left(A, B, List) :-
    append(_, [A|Rest], List),
    memberchk(B, Rest).

chest_code(Code) :-
    findall(S, symbol(S), Symbols),
    permutation(Symbols, Code),
    (Code = [crown|_] ; last(Code, crown)),
    nextto(moon, sun, Code),
    somewhere_left(key, moon, Code),
    (nextto(star, crown, Code) ; nextto(crown, star, Code)),
    somewhere_left(sun, star, Code).

% The clock time is calculated from the chest code
clock_time(Hour, Minute) :-
    chest_code(Code), !,
    nth1(Moon, Code, moon),
    nth1(Crown, Code, crown),
    nth1(Star, Code, star),
    Hour is Moon * Crown,
    Minute is Star * 10.

% ---------- ACTIONS ----------

% Take the diary from the side table
perform_action(take_diary, Message) :-
    is_solved(puzzle1),
    \+ has_item(book),
    collect(side_table),
    Message = 'You found an old diary. Something is written about the chest...'.

perform_action(take_diary, Message) :-
    has_item(book),
    Message = 'You already have the diary!'.

perform_action(take_diary, Message) :-
    \+ is_solved(puzzle1),
    Message = 'Find the first seal piece first!'.


% Inspect the chest
perform_action(inspect_chest, Message) :-
    is_solved(chest),
    Message = 'The chest is already open and empty.'.

perform_action(inspect_chest, Message) :-
    \+ is_solved(chest),
    has_item(book),
    reveal(chest_lock),
    Message = 'The diary explains the five symbol lock.'.

perform_action(inspect_chest, Message) :-
    \+ has_item(book),
    Message = 'A chest with five symbol wheels. You need a clue.'.


% Open the chest with a code
perform_action(open_chest(Code), Message) :-
    is_revealed(chest_lock),
    \+ is_solved(chest),
    chest_code(Code),
    mark_solved(chest),
    collect(chest),
    Message = 'The chest is open! You found a flashlight.'.

perform_action(open_chest(Code), Message) :-
    \+ chest_code(Code),
    Message = 'The lock does not move. Check the clues again!'.


% Inspect and light the painting
perform_action(inspect_painting, Message) :-
    \+ is_revealed(riddle),
    Message = 'The painting is too dark to see any details.'.

perform_action(inspect_painting, Message) :-
    is_revealed(riddle),
    Message = 'The hidden writing is still glowing.'.

perform_action(light_painting, Message) :-
    can_use(flashlight),
    reveal(riddle),
    Message = 'The light reveals hidden writing on the painting!'.


% Inspect the clock and set the time
perform_action(inspect_clock, Message) :-
    is_solved(clock),
    Message = 'The clock drawer is empty.'.

perform_action(inspect_clock, Message) :-
    \+ is_solved(clock),
    is_revealed(riddle),
    Message = 'The clock hands can be moved.'.

perform_action(inspect_clock, Message) :-
    \+ is_revealed(riddle),
    Message = 'The clock can be adjusted, but to what time?'.

perform_action(set_clock(Hour, Minute), Message) :-
    is_revealed(riddle),
    \+ is_solved(clock),
    clock_time(Hour, Minute),
    mark_solved(clock),
    collect(clock),
    Message = 'CLICK! A secret drawer in the clock holds a screwdriver.'.

perform_action(set_clock(Hour, Minute), Message) :-
    \+ clock_time(Hour, Minute),
    Message = 'Nothing happens. Wrong time!'.


% Inspect and unscrew the mirror
perform_action(inspect_mirror, Message) :-
    \+ is_solved(puzzle2),
    Message = 'The mirror is held by tight screws.'.

perform_action(inspect_mirror, Message) :-
    is_solved(puzzle2),
    Message = 'There is nothing else behind the mirror.'.

perform_action(unscrew_mirror, Message) :-
    can_use(screwdriver),
    \+ is_solved(puzzle2),
    collect(mirror),
    mark_solved(puzzle2),
    Message = 'You found the SECOND seal piece behind the mirror! One piece left.'.
% ==========================================
% PUZZLE 3: THIRD SEAL PIECE
% ==========================================

% ---------- FACTS ----------

item_location(brass_handle, statue).
item_location(blue_crystal, armillary_sphere).
item_location(seal_piece3, pedestal).

is_tool(brass_handle).
is_tool(blue_crystal).

puzzle_piece(seal_piece3).

% ---------- ACTIONS ----------

% 1. Search behind the statue for the brass handle
perform_action(search_statue, Message) :-
    is_solved(puzzle2),
    \+ has_item(brass_handle),
    collect(statue),
    Message = 'Behind the statue you found a brass handle!'.

perform_action(search_statue, Message) :-
    has_item(brass_handle),
    Message = 'You already took the brass handle from here.'.

perform_action(search_statue, Message) :-
    \+ is_solved(puzzle2),
    Message = 'Find the second seal piece first!'.


% 2. Inspect the golden sphere and turn it with the handle
perform_action(inspect_sphere, Message) :-
    is_opened(armillary_sphere),
    Message = 'The golden sphere is open and empty.'.

perform_action(inspect_sphere, Message) :-
    \+ is_opened(armillary_sphere),
    Message = 'The golden sphere is stuck. It needs a handle to turn it.'.

perform_action(turn_sphere, Message) :-
    can_use(brass_handle),
    \+ has_item(blue_crystal),
    open_object(armillary_sphere),
    collect(armillary_sphere),
    Message = 'You attached the handle and turned the sphere. It opens, and a blue crystal falls out!'.

perform_action(turn_sphere, Message) :-
    has_item(blue_crystal),
    Message = 'The golden sphere is already open and empty.'.

perform_action(turn_sphere, Message) :-
    \+ has_item(brass_handle),
    Message = 'The golden sphere is stuck. You need a handle to turn it.'.


% 3. Inspect the pedestal and place the crystal on it
perform_action(inspect_pedestal, Message) :-
    is_solved(puzzle3),
    Message = 'The pedestal drawer is open and empty.'.

perform_action(inspect_pedestal, Message) :-
    \+ is_solved(puzzle3),
    Message = 'A pedestal with a round hollow in the light. Something is missing...'.

perform_action(place_crystal, Message) :-
    can_use(blue_crystal),
    \+ is_solved(puzzle3),
    open_object(pedestal),
    collect(pedestal),
    mark_solved(puzzle3),
    Message = 'The crystal catches the light and a hidden drawer opens. You found the THIRD seal piece!'.

perform_action(place_crystal, Message) :-
    is_solved(puzzle3),
    Message = 'You already took the third seal piece from here.'.

perform_action(place_crystal, Message) :-
    \+ has_item(blue_crystal),
    Message = 'The hollow needs something that can catch the light.'.


% ==========================================
% FINAL PUZZLE: THE SEAL, THE KEY AND THE DOOR
% ==========================================

% ---------- FACTS ----------

item_location(master_key, vase).

is_tool(master_key).

% ---------- RULES ----------

% Remove an item from a list (recursion)
remove_from_list(_, [], []).

remove_from_list(Item, [Item|Tail], Tail).

remove_from_list(Item, [Head|Tail], [Head|NewTail]) :-
    Item \= Head,
    remove_from_list(Item, Tail, NewTail).


% Remove an item from the inventory
remove_item(Item) :-
    inventory(List),
    remove_from_list(Item, List, NewList),
    retractall(inventory(_)),
    assertz(inventory(NewList)).


% The order the seal pieces must be placed in the ring of the door:
% 1. the piece from behind the mirror, 2. the piece from under the floor,
% 3. the piece from the pedestal drawer
seal_order([seal_piece2, seal_piece1, seal_piece3]).


% Give the placed pieces back to the player (recursion)
return_pieces([]).

return_pieces([Piece|Tail]) :-
    add_item(Piece),
    return_pieces(Tail).

% ---------- ACTIONS ----------

% 1. Put ONE seal piece into the round hollow of the door.
% The pieces only fit in the right order (see seal_order/1).
% A wrong piece makes all placed pieces pop back out.

% Right piece: it is the next one in the order
perform_action(place_piece(Piece), Message) :-
    has_item(Piece),
    puzzle_piece(Piece),
    \+ is_solved(seal),
    placed_pieces(Placed),
    count_list(Placed, Count),
    seal_order(Order),
    nth0(Count, Order, Piece),
    !,
    remove_item(Piece),
    add_to_list(Piece, Placed, NewPlaced),
    retractall(placed_pieces(_)),
    assertz(placed_pieces(NewPlaced)),
    Total is Count + 1,
    (
        Total =:= 3
        ->
        mark_solved(seal),
        Message = 'The three pieces fit perfectly and form a golden circle! The key that opens this door is hidden in something related to nature...'
        ;
        Message = 'The piece clicks into place in the ring.'
    ).

% Already complete
perform_action(place_piece(_), Message) :-
    is_solved(seal),
    !,
    Message = 'The seal is already complete. Now find the key that opens the door!'.

% Wrong piece: everything pops back out
perform_action(place_piece(Piece), Message) :-
    has_item(Piece),
    puzzle_piece(Piece),
    !,
    placed_pieces(Placed),
    return_pieces(Placed),
    retractall(placed_pieces(_)),
    assertz(placed_pieces([])),
    Message = 'Wrong order! The ring shakes and all the pieces pop back out. Think about where you found each one.'.

perform_action(place_piece(_), Message) :-
    Message = 'That does not fit into the ring.'.


% 2. Look at the door
perform_action(inspect_door, Message) :-
    is_solved(door),
    Message = 'The door is wide open. You escaped!'.

perform_action(inspect_door, Message) :-
    \+ is_solved(door),
    is_solved(seal),
    Message = 'The door is locked. The seal is complete, but you still need the key.'.

perform_action(inspect_door, Message) :-
    \+ is_solved(door),
    \+ is_solved(seal),
    Message = 'A heavy locked door with a round hollow in its center. Something should fit there...'.


% 3. Search the two hanging plants (no key here)
perform_action(search_plant, Message) :-
    is_solved(seal),
    Message = 'You search through the hanging leaves, but there is no key here.'.

perform_action(search_plant, Message) :-
    \+ is_solved(seal),
    Message = 'Just a plant hanging from the wall.'.


% 4. Search the vase of flowers (the master key is hidden here)
perform_action(search_vase, Message) :-
    is_solved(seal),
    \+ is_solved(vase),
    collect(vase),
    mark_solved(vase),
    Message = 'You reach into the vase and find a master key hidden among the flowers!'.

perform_action(search_vase, Message) :-
    is_solved(vase),
    Message = 'You already took the master key from the vase.'.

perform_action(search_vase, Message) :-
    \+ is_solved(seal),
    Message = 'A vase of fresh flowers. Nothing unusual about it.'.


% 5. Open the door with the master key
perform_action(open_door, Message) :-
    can_use(master_key),
    is_solved(seal),
    \+ is_solved(door),
    open_object(door),
    mark_solved(door),
    Message = 'The master key turns with a click and the door swings open. You escaped the room!'.

perform_action(open_door, Message) :-
    is_solved(door),
    Message = 'The door is already open.'.

perform_action(open_door, Message) :-
    \+ can_use(master_key),
    Message = 'You need the master key to open this door!'.


% 8. UNKNOWN ACTION
% Keep this directly after all perform_action rules

perform_action(_, 'You cannot do that right now!').
