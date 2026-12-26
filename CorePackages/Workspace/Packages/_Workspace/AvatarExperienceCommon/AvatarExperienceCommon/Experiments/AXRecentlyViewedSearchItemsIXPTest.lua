local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local IXPUtils = require(parent.IXPUtils)

game:DefineFastFlag("AXRecentlyViewedSearchItemsEnabled4", false)

game:DefineFastFlag("AXRecentlyViewedSearchItemsEnabledForAll4", false)

game:DefineFastFlag("AXRecentlyViewedSearchItemsPositionTop4", false)
game:DefineFastFlag("AXRecentlyViewedSearchItemsSaveInCatalog4", false)

return IXPUtils.defineIXPTest({
	name = "AvatarMarketplace.UA.RecentlyViewedSearchItems",
	recordExposure = false,

	layer = AppUserLayers.AvatarExperienceUASearchView,

	getIsUserInExperiment = function(data): boolean
		return data.enableRecentlyViewedItems ~= nil
			and data.recentlyViewedSearchItemsPositionTop ~= nil
			and data.recentlyViewedSearchItemsSaveInCatalog ~= nil
	end,

	getDependentFlagsEnabled = function(): boolean
		return true
	end,

	getEnabledFlag = function()
		return game:GetFastFlag("AXRecentlyViewedSearchItemsEnabled4")
	end,

	getEnabledForAllFlag = function()
		return game:GetFastFlag("AXRecentlyViewedSearchItemsEnabledForAll4")
	end,

	variables = {
		EnabledForUser = function(p, userId)
			return userId or p.enableRecentlyViewedItems
		end,
		EnabledTopVariant = function(p)
			local recentlyViewedSearchItemsPositionTop = p.recentlyViewedSearchItemsPositionTop
			return game:GetFastFlag("AXRecentlyViewedSearchItemsPositionTop4")
				or recentlyViewedSearchItemsPositionTop == true
		end,
		EnabledSaveInCatalog = function(p)
			local recentlyViewedSearchItemsSaveInCatalog = p.recentlyViewedSearchItemsSaveInCatalog
			return game:GetFastFlag("AXRecentlyViewedSearchItemsSaveInCatalog4")
				or recentlyViewedSearchItemsSaveInCatalog == true
		end,
	},
})