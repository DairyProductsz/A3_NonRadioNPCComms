class CfgPatches {
	class main {
		name = "Non-Radio NPC Comms";
		author = "DairyProductsz";
		url = "https://github.com/DairyProductsz/A3_NonRadioNPCComms";

		requiredVersion = 2.22;
		requiredAddons[] = {};
		units[] = {};
		weapons[] = {};
	};
};

class CfgFunctions {
	class NRNC {
		file = "\z\nrnc\addons\main\functions";
		class functions {
			class preInit {
                preInit = 1;
            };
			class postInit {
                postInit = 1;
            };
			class cleanup {};
			class canQueueSubtitles {};
			class connectToGroup {};
			class getOrderPrefixMessage {};
			class getDistanceOrGrid {};
			class getDirection {};
			class queueSpeech {};
			class resetCommVariables {};
			class handleClientVehicleCommands {};
			class onUnitGroupJoin {};
			class setupLocalizedText {};
		};
	};
};
