class CfgPatches {
	class main {
		name = "Non-Radio AI Comms";
		author = "DairyProductsz";
		url = "https://github.com/DairyProductsz/A3_NonRadioAIComms";

		requiredVersion = 2.22;
		requiredAddons[] = {};
		units[] = {};
		weapons[] = {};
	};
};

class CfgFunctions {
	class NRAIC {
		file = "\z\nraic\addons\main\functions";
		class functions {
			class cleanup {};
			class clientHasRadio {};
			class connectRadiolessCommsToGroup {};
			class formatOrderTextPrefix {};
			class getDistanceDirectionText {};
			class subtitle {};
			class vehicleSpeak {};
            class init {
                postInit = 1;
            };
		};
	};
};
