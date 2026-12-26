local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager
local SharedFlags = require(parent.SharedFlags)

local defineFastString = game:DefineFastString("FStringSquadRegroupExpLayer", "Party.Coordination.UnifyCoplay")
local defineFastString2 = game:DefineFastString("SquadEnableRegroupVariant", "enableSquadRegroup")

local FFlagForceEnableSquadRegroup = SharedFlags.FFlagForceEnableSquadRegroup
local FFlagEnableSquadRegroupExperimentation = SharedFlags.FFlagEnableSquadRegroupExperimentation

local function getIsUserInTreatment(defineFastString3: string) -- 1 equivalent call inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)

	if layerVariables and layerVariables[defineFastString3] ~= nil then
		return layerVariables[defineFastString3]
	end

	return false
end

local function getSquadRegroupEnabled()
	return FFlagForceEnableSquadRegroup
		or FFlagEnableSquadRegroupExperimentation and getIsUserInTreatment(defineFastString2) -- inferred equivalent call
end

local function logExposure()
	if
		not FFlagForceEnableSquadRegroup
		and FFlagEnableSquadRegroupExperimentation
		and ExperimentCacheManager.default:getLayerVariables(defineFastString) ~= nil
	then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	getSquadRegroupEnabled = getSquadRegroupEnabled,
	logExposure = logExposure,
}