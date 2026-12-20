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
			class preInit {
                preInit = 1;
            };
			class postInit {
                postInit = 1;
            };
			class cleanup {};
			class canQueueSubtitles {};
			class connectToGroup {};
			class formatOrderTextPrefix {};
			class getDistanceDirectionText {};
			class queueSpeech {};
			class resetCommVariables {};
		};
	};
};
