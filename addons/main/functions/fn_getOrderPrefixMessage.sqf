/*
	Author: DairyProductsz

	Description:
		Calculates the prefix for subtitles that specify who the order is directed to, replicating vanilla subtitles.

	Parameter(s):
		0: ARRAY - Group of units that the prefix references. Presumably, this is a list of units that were given an order.

	Returns:
		STRING - The resulting prefix.

    Examples:
        private _arrayOfUnits = [_unit2, _unit3, _unit4, _unit6];
		private _orderPrefix = [_arrayOfUnits] call NRNC_fnc_getOrderPrefixMessage;
        // _orderPrefix is now "2..4, 6"
*/

params["_orderedUnits"];

private _count = count _orderedUnits;
private _groupSize = count units NRNC_currentGroup;
private _prefixMessage = [];

private _altPrefixSystem = true;
if (_count <= 3) then {
    {
        private _unit = _x;
        private _nameSound = nameSound _unit;

        if (_nameSound isEqualTo "") exitWith {
            _altPrefixSystem = false;
        };
    } forEach _orderedUnits;

    if (!_altPrefixSystem) exitWith {};

    {
        private _unit = _x;
        private _name = name _unit;
        _prefixMessage pushBack _name;
        if (_forEachIndex < (_count - 1)) then {
            _prefixMessage pushBack ", ";
        };
    } forEach _orderedUnits;

    _prefixMessage = _prefixMessage joinString "";
} else {
    _altPrefixSystem = false;
};

if (_altPrefixSystem) exitWith {
    _prefixMessage;
};

if (_count isEqualTo (_groupSize - 1) && (_groupSize > 2)) then {
    _prefixMessage = NRNC_localizedTexts get "all";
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

    _prefixMessage = _prefixMessage joinString "";
};

_prefixMessage;
