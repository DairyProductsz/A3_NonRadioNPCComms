/*
	Author: DairyProductsz

	Description:
		If CBA_fnc_addSetting exists, initialize NRAIC_maxSubtitleRange as a CBA setting.
        Called by config.cpp.

	Parameter(s):
		None.

	Returns:
		TRUE - Successful execution.
*/

if (!(isNil "CBA_fnc_addSetting")) then {
	[
		"NRAIC_maxSubtitleRange",
		"SLIDER",
		["Max Subtitle Distance", "Max distance you can be from a unit to still see their subtitles."],
		"Non-Radio AI Comms",
		[0, 85, 50, 0],
		1
	] spawn CBA_fnc_addSetting;
};

true;
