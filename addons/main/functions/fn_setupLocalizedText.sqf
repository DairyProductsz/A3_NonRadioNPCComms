/*
	Author: DairyProductsz

	Description:
		Calculates and store all localized subtitles in NRNC_localizedTexts.

	Parameter(s):
		None.

	Returns:
		TRUE - Successful execution.
*/

NRNC_localizedTexts = createHashMapFromArray [
    ["action", localize "str_action"],
    ["all", localize "str_word_all"],
    ["allGroup", localize "str_word_allgroup"],
    ["behaviourAware", localize "str_a3___1___aware"],
    ["behaviourCombat", localize "str_a3___1___combat"],
    ["behaviourRelax", localize "str_a3___1___relax"],
    ["behaviourStealth", localize "str_a3___1___stealth"],
    ["cancelManualFire", localize "str_a3_cancel_manual_fire"],
    ["ceaseFire", localize "str_a3___2_1___cease_fire"],
    ["contact", localize "str_a3_contact____etargets____esenderdis_abs____esenderdir_1"],
    ["contactClose", localize "str_a3_contact____etargets"],
    ["contactGrid", localize "str_a3_contact____etargets___grid___egrid"],
    ["disarmMine", localize "str_a3___1_1___disarm_mine"],
    ["disengage", localize "str_a3___1_1___disengage"],
    ["dismount", localize "str_a3___1_1___dismount"],
    ["engage", localize "str_a3___1___engage_____2____6"],
    ["engageClose", localize "str_a3___1___engage_____2"],
    ["engageGrid", localize "str_a3___1___engage_____2___grid___4"],
    ["engageNoTarget", localize "str_a3___1___engage"],
    ["formationColumn", localize "str_a3_formation___column"],
    ["formationDiamond", localize "str_a3_formation___diamond"],
    ["formationEchelonL", localize "str_a3_formation___echelon_l_"],
    ["formationEchelonR", localize "str_a3_formation___echelon_r_"],
    ["formationFile", localize "str_a3_formation___file"],
    ["formationLine", localize "str_a3_formation___line"],
    ["formationStaggeredColumn", localize "str_a3_formation___staggered_col_"],
    ["formationVee", localize "str_a3_formation___vee"],
    ["formationWedge", localize "str_a3_formation___wedge"],
    ["fragOut", localize "str_a3_frag_out"],
    ["freeToEngage", localize "str_a3___1_1___free_to_engage"],
    ["getIn", localize "str_a3___1_1___get_in"],
    ["getSupport", localize "str_a3___1_1___get_support____2____3"],
    ["healSelf", localize "str_a3___1_1___patch_yourself_up"],
    ["healSoldier", localize "str_a3___1_1___heal____2"],
    ["holdFire", localize "str_a3___1_1___hold_fire"],
    ["infantrySubtitle", localize "str_a3_namesound_veh_infantry_p"],
    ["kia", localize "str_a3___1_1___kia"],
    ["lowFuel", localize "str_a3_low_fuel"],
    ["manualFire", localize "str_a3_manual_fire"],
    ["move", localize "str_a3__munit___move____mgrpdis_abs____mgrpdir_1"],
    ["moveClose", localize "str_a3__munit___move____mgrpdir_1"],
    ["moveGrid", localize "str_a3__munit___move___grid___mgrid"],
    ["noFuel", localize "str_a3_no_fuel"],
    ["openFire", localize "str_a3___1_1___open_fire"],
    ["rearm", localize "str_a3___1_1___rearm____2____3"],
    ["refuel", localize "str_a3___1_1___refuel_vehicle____2____3"],
    ["repair", localize "str_a3___1___repair____2"],
    ["smokeOut", localize "str_a3_smoke_out"],
    ["stop", localize "str_a3___1_1___stop"],
    ["suppressiveFire", localize "str_a3_suppressive_fire_"],
    ["takeCover", localize "str_a3___1___take_cover"],
    ["takingCommand", localize "str_a3___1___taking_command"],
    ["target", localize "str_a3___1___target_____2____6"],
    ["targetClose", localize "str_a3___1___target_____2"],
    ["targetGrid", localize "str_a3___1___target_____2___grid___4"],
    ["vehicleKeepFormation", localize "str_a3_keep_formation"],
    ["vehicleStop", localize "str_a3_stop"],
    ["vehicleTarget", localize "str_a3_target____1____6_abs____7_cmps"],
    ["vehicleTargetClose", localize "str_a3_target____1____2"],
    ["vehicleTargetGrid", localize "str_a3_target____1___grid___3"],

    // Directions
    ["cmpDirection0", localize "str_q_north"],
    ["cmpDirection15", localize "str_a3_arguments_direction_compass2_15_0"],
    ["cmpDirection30", localize "str_a3_arguments_direction_compass2_30_0"],
    ["cmpDirection45", localize "str_q_north_east"],
    ["cmpDirection60", localize "str_a3_arguments_direction_compass2_60_0"],
    ["cmpDirection75", localize "str_a3_arguments_direction_compass2_75_0"],
    ["cmpDirection90", localize "str_q_east"],
    ["cmpDirection105", localize "str_a3_arguments_direction_compass2_105_0"],
    ["cmpDirection120", localize "str_a3_arguments_direction_compass2_120_0"],
    ["cmpDirection135", localize "str_q_south_east"],
    ["cmpDirection150", localize "str_a3_arguments_direction_compass2_150_0"],
    ["cmpDirection165", localize "str_a3_arguments_direction_compass2_165_0"],
    ["cmpDirection180", localize "str_q_south"],
    ["cmpDirection195", localize "str_a3_arguments_direction_compass2_195_0"],
    ["cmpDirection210", localize "str_a3_arguments_direction_compass2_210_0"],
    ["cmpDirection225", localize "str_q_south_west"],
    ["cmpDirection240", localize "str_a3_arguments_direction_compass2_240_0"],
    ["cmpDirection255", localize "str_a3_arguments_direction_compass2_255_0"],
    ["cmpDirection270", localize "str_q_west"],
    ["cmpDirection285", localize "str_a3_arguments_direction_compass2_285_0"],
    ["cmpDirection300", localize "str_a3_arguments_direction_compass2_300_0"],
    ["cmpDirection315", localize "str_q_north_west"],
    ["cmpDirection330", localize "str_a3_arguments_direction_compass2_330_0"],
    ["cmpDirection345", localize "str_a3_arguments_direction_compass2_345_0"],
    ["relDirection0", localize "str_a3_arguments_direction_relative1_0_0"],
    ["relDirection90", localize "str_a3_arguments_direction_relative1_90_0"],
    ["relDirection180", localize "str_a3_arguments_direction_relative1_180_0"],
    ["relDirection270", localize "str_a3_arguments_direction_relative1_270_0"],

    // Distances
    ["distance75", localize "STR_WORD_DIST75"],
    ["distance100", localize "STR_WORD_DIST100"],
    ["distance200", localize "STR_WORD_DIST200"],
    ["distance300", localize "STR_WORD_DIST300"],
    ["distance400", localize "STR_WORD_DIST400"],
    ["distance500", localize "STR_WORD_DIST500"],
    ["distance600", localize "STR_WORD_DIST600"],
    ["distance700", localize "STR_WORD_DIST700"],
    ["distance800", localize "STR_WORD_DIST800"],
    ["distance1000", localize "STR_WORD_DIST1000"],
    ["distance1500", localize "STR_WORD_DIST1500"],
    ["distance2000", localize "STR_WORD_DIST2000"],
    ["distance2500", localize "STR_WORD_DIST2500"]
];


private _localizedCeaseFire = NRNC_localizedTexts get "ceaseFire";
_localizedCeaseFire = _localizedCeaseFire regexReplace ["2\.1", "1"];
NRNC_localizedTexts set ["ceaseFire", _localizedCeaseFire];

private _localizedContact = NRNC_localizedTexts get "contact";
_localizedContact = _localizedContact regexReplace ["2", "1"];
_localizedContact = _localizedContact regexReplace ["7\.101", "2"];
_localizedContact = _localizedContact regexReplace ["8\.1", "3"];
NRNC_localizedTexts set ["contact", _localizedContact];

private _localizedContactClose = NRNC_localizedTexts get "contactClose";
_localizedContactClose = _localizedContactClose regexReplace ["2", "1"];
NRNC_localizedTexts set ["contactClose", _localizedContactClose];

private _localizedContactGrid = NRNC_localizedTexts get "contactGrid";
_localizedContactGrid = _localizedContactGrid regexReplace ["2", "1"];
_localizedContactGrid = _localizedContactGrid regexReplace ["3", "2"];
NRNC_localizedTexts set ["contactGrid", _localizedContactGrid];

private _localizedDisarmMine = NRNC_localizedTexts get "disarmMine";
_localizedDisarmMine = _localizedDisarmMine regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["disarmMine", _localizedDisarmMine];

private _localizedDisengage = NRNC_localizedTexts get "disengage";
_localizedDisengage = _localizedDisengage regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["disengage", _localizedDisengage];

private _localizedDismount = NRNC_localizedTexts get "dismount";
_localizedDismount = _localizedDismount regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["dismount", _localizedDismount];

private _localizedEngage = NRNC_localizedTexts get "engage";
_localizedEngage = _localizedEngage regexReplace ["6", "3"];
NRNC_localizedTexts set ["engage", _localizedEngage];

private _localizedEngageGrid = NRNC_localizedTexts get "engageGrid";
_localizedEngageGrid = _localizedEngageGrid regexReplace ["4", "3"];
NRNC_localizedTexts set ["engageGrid", _localizedEngageGrid];

private _localizedFreeToEngage = NRNC_localizedTexts get "freeToEngage";
_localizedFreeToEngage = _localizedFreeToEngage regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["freeToEngage", _localizedFreeToEngage];

private _localizedGetIn = NRNC_localizedTexts get "getIn";
_localizedGetIn = _localizedGetIn regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["getIn", _localizedGetIn];

private _localizedGetSupport = NRNC_localizedTexts get "getSupport";
_localizedGetSupport = _localizedGetSupport regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["getSupport", _localizedGetSupport];

private _localizedHealSelf = NRNC_localizedTexts get "healSelf";
_localizedHealSelf = _localizedHealSelf regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["healSelf", _localizedHealSelf];

private _localizedHealSoldier = NRNC_localizedTexts get "healSoldier";
_localizedHealSoldier = _localizedHealSoldier regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["healSoldier", _localizedHealSoldier];

private _localizedHoldFire = NRNC_localizedTexts get "holdFire";
_localizedHoldFire = _localizedHoldFire regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["holdFire", _localizedHoldFire];

private _localizedKia = NRNC_localizedTexts get "kia";
_localizedKia = _localizedKia regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["kia", _localizedKia];

private _localizedMove = NRNC_localizedTexts get "move";
_localizedMove = _localizedMove regexReplace ["3\.101", "2"];
_localizedMove = _localizedMove regexReplace ["4\.1", "3"];
NRNC_localizedTexts set ["move", _localizedMove];

private _localizedMoveClose = NRNC_localizedTexts get "moveClose";
_localizedMoveClose = _localizedMoveClose regexReplace ["4\.1", "2"];
NRNC_localizedTexts set ["moveClose", _localizedMoveClose];

private _localizedOpenFire = NRNC_localizedTexts get "openFire";
_localizedOpenFire = _localizedOpenFire regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["openFire", _localizedOpenFire];

private _localizedRearm = NRNC_localizedTexts get "rearm";
_localizedRearm = _localizedRearm regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["rearm", _localizedRearm];

private _localizedRefuel = NRNC_localizedTexts get "refuel";
_localizedRefuel = _localizedRefuel regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["refuel", _localizedRefuel];

private _localizedStop = NRNC_localizedTexts get "stop";
_localizedStop = _localizedStop regexReplace ["1\.1", "1"];
NRNC_localizedTexts set ["stop", _localizedStop];

private _localizedTarget = NRNC_localizedTexts get "target";
_localizedTarget = _localizedTarget regexReplace ["6", "3"];
NRNC_localizedTexts set ["target", _localizedTarget];

private _localizedTargetGrid = NRNC_localizedTexts get "targetGrid";
_localizedTargetGrid = _localizedTargetGrid regexReplace ["4", "3"];
NRNC_localizedTexts set ["targetGrid", _localizedTargetGrid];

private _localizedVehicleTarget = NRNC_localizedTexts get "vehicleTarget";
_localizedVehicleTarget = _localizedVehicleTarget regexReplace ["6\.101", "2"];
_localizedVehicleTarget = _localizedVehicleTarget regexReplace ["7\.101", "3"];
NRNC_localizedTexts set ["vehicleTarget", _localizedVehicleTarget];

private _localizedVehicleTargetGrid = NRNC_localizedTexts get "vehicleTargetGrid";
_localizedVehicleTargetGrid = _localizedVehicleTargetGrid regexReplace ["3", "2"];
NRNC_localizedTexts set ["vehicleTargetGrid", _localizedVehicleTargetGrid];


true;
