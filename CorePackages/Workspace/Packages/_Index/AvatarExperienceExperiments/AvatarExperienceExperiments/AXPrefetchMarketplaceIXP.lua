local AvatarExperienceExperiments = script:FindFirstAncestor("AvatarExperienceExperiments")
local parent = AvatarExperienceExperiments.Parent

local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local IXPUtils = require(parent.IXPUtils)

local enabledFlag = game:DefineFastFlag("AXPrefetchMarketplaceIXP5", false)

local enabled = game:DefineFastFlag("AXPrefetchMarketplaceIXPEnabledForAll5", false)

return IXPUtils.defineIXPTest({
	name = "AvatarMarketplace.UA.PrefetchMarketplace",

	layer = AppUserLayers.AvatarExperienceUAMarketplaceView,
	recordExposure = false,

	getIsUserInExperiment = function(p): boolean
		return p.enableMarketplacePrefetch ~= nil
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
			return userId or p.enableMarketplacePrefetch ~= nil
		end,
		EnabledForUser = function(p, userId)
			return userId or p.enableMarketplacePrefetch or false
		end,
	},
})