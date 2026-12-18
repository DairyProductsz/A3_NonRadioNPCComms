NRAIC_queue resize 0;
NRAIC_lowPriorityQueue resize 0;
NRAIC_sendIfQueuesClear resize 0;
NRAIC_nextAllowedSpeech = -1;

NRAIC_newContactReport resize 0;
NRAIC_nextContactReportUpdate = -1;

["itemRemove", ["NRAIC_radiolessCommsLoop"]] call BIS_fnc_loop;

{ // Cleanup any vehicle speaker handling
    private _speaker = speaker _x;
    if (_x isEqualTo "novoice") then {
        private _originalSpeaker = _x getVariable ["originalSpeaker", "novoice"];
        _x setSpeaker _originalSpeaker;
    };
    _x setVariable ["handleVehicleSpeaker", false];
} forEach (units NRAIC_currentGroup);

{
    _object = _x select 0;
    _EHType = _x select 1;
    _EHIndex = _x select 2;
    _object removeEventHandler [_EHType, _EHIndex];
} forEach NRAIC_events;

{
    _x setVariable ["spotted", false];
} forEach NRAIC_spottedHistory;

NRAIC_spottedHistory resize 0;
