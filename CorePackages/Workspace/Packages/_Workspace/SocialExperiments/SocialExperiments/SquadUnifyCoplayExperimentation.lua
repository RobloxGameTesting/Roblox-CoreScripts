local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString("SquadsUnifyCoplayExpLayer", "Party.Formation.Create.PartyNudge")

local defineFastString2 = game:DefineFastString(
	"SquadsUnifyCoplayOneOnOnePartyCreationVariant",
	"enableOneOnOnePartyCreation"
)

local defineFastString3 = game:DefineFastString(
	"SquadsUnifyCoplayMultiInvitePartyCreationVariant",
	"enableMultiInvitePartyCreation"
)

local oneOnOnePartyCreationEnabled = game:DefineFastFlag("EnableSquadsUnifyCoplayOneOnOnePartyCreation_dev", false)

local multiInvitePartyCreationEnabled = game:DefineFastFlag(
	"EnableSquadsUnifyCoplayMultiInvitePartyCreation_dev",
	false
)

local defineFastFlag = game:DefineFastFlag("EnableSquadsUnifyCoplayExperimentation_dev", false)
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled

local function getIsUserInTreatment(defineFastString4: string) -- 2 equivalent calls inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString4] ~= nil then
		return layerVariables[defineFastString4]
	end

	return false
end

local function getOneOnOnePartyCreationEnabled()
	return oneOnOnePartyCreationEnabled
		or defineFastFlag and getIsUserInTreatment(defineFastString2) and GetFFlagIsSquadEnabled() -- inferred equivalent call
end

local function getMultiInvitePartyCreationEnabled()
	return multiInvitePartyCreationEnabled
		or defineFastFlag and getIsUserInTreatment(defineFastString3) and GetFFlagIsSquadEnabled() -- inferred equivalent call
end

local function logExposure()
	if defineFastFlag and ExperimentCacheManager.default:getLayerVariables(defineFastString) ~= nil then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	getOneOnOnePartyCreationEnabled = getOneOnOnePartyCreationEnabled,
	getMultiInvitePartyCreationEnabled = getMultiInvitePartyCreationEnabled,
	logExposure = logExposure,
}