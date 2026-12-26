local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local SeenImpressionsStore = AvatarExperienceAnalytics.Store.SeenImpressionsStore
local Category = SeenImpressionsStore.Category

local function useSessionSeenImpressionFilter(p: string)
	return React.useCallback(function(p2: number): boolean
		local text = "CatalogSort_" .. p .. "_" .. p2
		if SeenImpressionsStore.hasSeen(Category.WidgetItems, text) then
			return false
		end
		SeenImpressionsStore.markSeen(Category.WidgetItems, text)
		return true
	end, { p })
end

return useSessionSeenImpressionFilter