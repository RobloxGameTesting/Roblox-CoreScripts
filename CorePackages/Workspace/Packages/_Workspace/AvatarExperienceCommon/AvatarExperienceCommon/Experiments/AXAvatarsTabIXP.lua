local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local IXPUtils = require(parent.IXPUtils)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXAvatarsTabIXP = AvatarExperienceFlags.FFlagAXAvatarsTabIXP
local FFlagAXAvatarsTabIXPEnabledForAll = AvatarExperienceFlags.FFlagAXAvatarsTabIXPEnabledForAll

return IXPUtils.defineIXPTest({
	name = "AvatarExperience.UA.MarketplaceView.AvatarsTab",

	layer = AppUserLayers.AvatarExperienceUAMarketplaceView,
	recordExposure = false,

	getIsUserInExperiment = function(p): boolean
		return p.IsAvatarsTabEnabled ~= nil
	end,

	getDependentFlagsEnabled = function(): boolean
		return true
	end,

	getEnabledFlag = function()
		return FFlagAXAvatarsTabIXP
	end,

	getEnabledForAllFlag = function()
		return FFlagAXAvatarsTabIXPEnabledForAll
	end,

	variables = {
		EnabledForUser = function(p, userId)
			return userId or p.IsAvatarsTabEnabled or false
		end,
	},
})