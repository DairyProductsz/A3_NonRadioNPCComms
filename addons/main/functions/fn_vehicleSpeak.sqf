params ["_unit", "_directSayConfig"];
private _speaker = _unit getVariable ["speaker", "NoVoice"];
_unit setSpeaker _speaker;
_unit directSay _directSayConfig;
_unit spawn { // TODO handle this a bit better
    params ["_unit"];
    sleep 0.1;
    _unit setSpeaker "NoVoice";
}
