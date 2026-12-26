local AvatarExperienceExperiments = script:FindFirstAncestor("AvatarExperienceExperiments")
local parent = AvatarExperienceExperiments.Parent

local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local IXPUtils = require(parent.IXPUtils)

local enabledFlag = game:DefineFastFlag("AXCatalogRealTimeRecommendationsIXPV2", false)

local enabled = game:DefineFastFlag("AXCatalogRealTimeRecommendationsIXPEnabledForAllV2", false)

return IXPUtils.defineIXPTest({
	name = "AvatarMarketplace.UA.PerfCatalogRealTimeRecommendations",

	layer = AppUserLayers.AvatarExperienceUAMarketplaceView,
	recordExposure = false,

	getIsUserInExperiment = function(p): boolean
		return p.catalogRealTimeRecommendations ~= nil
	end,

	getDependentFlagsEnabled = function(): boolean
		return true
	end,

	getEnabledFlag = function()
		return enabledFlag
	end,

	getEnabledForAllFlag = function()
		return enabled
	end,

	variables = {
		UserIsInExperiment = function(p, userId)
			return userId or p.catalogRealTimeRecommendations ~= nil
		end,
		EnabledForUser = function(p, userId)
			return userId or p.catalogRealTimeRecommendations or false
		end,
	},
})