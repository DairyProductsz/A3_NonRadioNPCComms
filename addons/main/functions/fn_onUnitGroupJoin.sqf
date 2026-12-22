params ["_unit"];

private _handlerUnitHit = _unit addEventHandler ["Hit", {
    params ["_unit", "_source", "_damage", "_instigator"];
    if (_unit isNotEqualTo player && _unit isNotEqualTo _instigator) then {
        private _instigatorGroup = group _instigator;

        if ((NRNC_currentGroup isEqualTo _instigatorGroup) && _damage > 0.05) then {
            // There is a cooldown for warnings from a specific unit and for friendly fire warnings in general
            private _lastFriendlyFireWarningUnit = time - (_unit getVariable ["lastFriendlyFireWarningUnit", -10]);
            private _lastFriendlyFireWarning = time - (_instigator getVariable ["lastFriendlyFireWarning", -10]);
            if (_lastFriendlyFireWarningUnit > 1.5 && _lastFriendlyFireWarning > 5) then {
                private _canQueueSubtitles = call NRNC_fnc_canQueueSubtitles;

                private _leader = leader NRNC_currentGroup;
                private _instigatorGroupId = groupId _instigator;
                private _highlight = _instigator isEqualTo player;

                if (alive _unit) then {
                    _instigator setVariable ["lastFriendlyFireWarning", time];
                    _unit setVariable ["lastFriendlyFireWarningUnit", time];

                    if (_canQueueSubtitles) then {
                        private _text = "";
                        if ((behaviour _unit) isEqualTo "COMBAT") then {
                            _text = localize "str_a3___1_1___hold_fire";
                            _text = _text regexReplace ["1\.1", "1"];
                            _text = format [_text, _instigatorGroupId];
                        } else {
                            _text = localize "str_a3___2_1___cease_fire";
                            _text = _text regexReplace ["2\.1", "1"];
                            _text = format [_text, _instigatorGroupId];
                        };

                        [_unit, _highlight, [_text], "SentCeaseFire"] call NRNC_fnc_queueSpeech;
                    };
                } else { // If subordinate killed, leader warns hold fire
                    if (_canQueueSubtitles && alive _leader && _leader isNotEqualTo player) then {
                        _instigator setVariable ["lastFriendlyFireWarning", time];

                        private _text = "";
                        if ((behaviour _leader) isEqualTo "COMBAT") then {
                            _text = localize "str_a3___1_1___hold_fire";
                            _text = _text regexReplace ["1\.1", "1"];
                            _text = format [_text, _instigatorGroupId];
                        } else {
                            _text = localize "str_a3___2_1___cease_fire";
                            _text = _text regexReplace ["2\.1", "1"];
                            _text = format [_text, _instigatorGroupId];
                        };

                        [_leader, _highlight, [_text], "SentCeaseFire"] call NRNC_fnc_queueSpeech;
                    };
                };
            };
        };
    };
}];
NRNC_events pushBack [_unit, "Hit", _handlerUnitHit];

private _handlerUnitFiring = _unit addEventHandler ["Fired", {
    params ["_unit", "_weapon", "_muzzle", "_mode", "_ammo", "_magazine", "_projectile", "_gunner"];
    private _canQueueSubtitles = call NRNC_fnc_canQueueSubtitles;

    if (_canQueueSubtitles && (behaviour _unit isEqualTo "COMBAT") && (_weapon isEqualTo "Throw")) then {
        if ("grenade" in (toLowerANSI _ammo)) then {
            private _text = localize "str_a3_frag_out";
            [_unit, false, [_text], "SentThrowingGrenade"] call NRNC_fnc_queueSpeech;
        } else {
            if ("smoke" in (toLowerANSI _ammo)) then {
                private _text = localize "str_a3_smoke_out";
                [_unit, false, [_text], "SentThrowingSmoke"] call NRNC_fnc_queueSpeech;
            };
        };
    };
}];
NRNC_events pushBack [_unit, "Fired", _handlerUnitFiring];

[_unit] call NRNC_fnc_resetCommVariables;
