local parent = script:FindFirstAncestor("DiscoveryUtils").Parent
local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString("LuaAppVerticalEfficiencyExpLayer", "PlayerApp.HomePage.UX")

local function getIsUserInTreatmentAndSendExposureLog(key: string) -- 1 equivalent call inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString, true)

	if layerVariables and layerVariables[key] ~= nil then
		ExperimentCacheManager.default:sendCustomExposureLog(defineFastString)
		return layerVariables[key]
	end

	return false
end

local function getIsProfileMovedToTopBar()
	return getIsUserInTreatmentAndSendExposureLog("IsProfileMovedToTopBar") -- inferred equivalent call
end

return { getIsProfileMovedToTopBar = getIsProfileMovedToTopBar }