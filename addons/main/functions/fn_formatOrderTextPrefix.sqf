/*
	Author: DairyProductsz

	Description:
		Calculates the prefix for subtitles that specify who the order is directed to, replicating vanilla subtitles.

	Parameter(s):
		0: ARRAY - Group of units that the prefix references. Presumably, this is a list of units that were given an order.

	Returns:
		ARRAY - The resulting prefix message.

    Examples:
        // Creating a move order message.
        private _arrayOfUnits = [_unit2, _unit3, _unit4, _unit6];
		private _message = [_arrayOfUnits] call NRAIC_fnc_formatOrderTextPrefix;
        // after joinString, text would now be "2..4, 6 "
        _message = _message pushBack " - Move";
        // after joinString, final text would now be "2..4, 6 - Move"
*/

params["_orderedUnits"];

private _count = count _orderedUnits;
private _groupSize = count units NRAIC_currentGroup;
private _prefixMessage = [];

if (_count isEqualTo (_groupSize - 1) && (_groupSize > 2)) then {
    _prefixMessage pushBack "All ";
} else {
    private _unitTextList = [];
    private _prevGroupId = 0;
    private _nextGroupId = 0;
    private _placeElipsePause = false;

    for "_i" from 0 to (_count - 1) do {
        private _groupId = groupId (_orderedUnits select _i);
        if (_i == 0) then {
            _unitTextList pushBack _groupId;
        } else {
            if (_i >= (_count - 1)) then {
                _unitTextList pushBack _groupId;
            } else {
                _prevGroupId = groupId (_orderedUnits select (_i - 1));
                _nextGroupId = groupId (_orderedUnits select (_i + 1));
                if (_groupId - _prevGroupId > 1 || _nextGroupId - _groupId > 1) then {
                    _placeElipsePause = false;
                    _unitTextList pushBack _groupId;
                } else {
                    if (!_placeElipsePause) then {
                        _placeElipsePause = true;
                        _unitTextList pushBack "..";
                    };
                };
            };
        };
    };

    private _maxUnitTextListIndex = count _unitTextList - 1;
    for "_i" from 0 to _maxUnitTextListIndex do {
        private _appendingText = _unitTextList select _i;
        _prefixMessage pushBack _appendingText;
        if (_appendingText isNotEqualTo ".." && _i + 1 <= _maxUnitTextListIndex) then {
            private _nextText = _unitTextList select _i + 1;
            if (_nextText isNotEqualTo "..") then {
                _prefixMessage pushBack ", ";
            };
        };
    };

    _prefixMessage pushBack " ";
};

_prefixMessage;
