params ["_unit", "_forceHighlight", "_message", "_directSayFallback", "_speakingTime"];
private _groupId = groupId _unit;
private _speechData = [NRAIC_nextAllowedSpeech, _unit, _forceHighlight, _message, _directSayFallback];

if (((_message find "Contact") isNotEqualTo -1) || (_message isEqualTo "Frag out") || (_message isEqualTo "Smoke out")) then {
    NRAIC_lowPriorityQueue pushBack _speechData;
} else {
    NRAIC_queue pushBack _speechData;
};
NRAIC_nextAllowedSpeech = time + _speakingTime;
