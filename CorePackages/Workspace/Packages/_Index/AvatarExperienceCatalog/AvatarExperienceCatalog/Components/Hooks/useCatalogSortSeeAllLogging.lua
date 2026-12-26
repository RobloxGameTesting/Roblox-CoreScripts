local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local ImpressionEnums = AvatarExperienceAnalytics.Enums.ImpressionEnums

local useCatalogPageMonolithDependencies = require(AvatarExperienceCatalog.Providers.useCatalogPageMonolithDependencies)

local function useCatalogSortSeeAllLogging(callback, p)
	local catalogPageMonolithDependencies = useCatalogPageMonolithDependencies()
	local catalogAnalytics = catalogPageMonolithDependencies.catalogAnalytics

	local ref = React.useRef(nil)

	local callback2 = React.useCallback(function()
		catalogAnalytics.widgetInteractionV2(p, ImpressionEnums.ActionType.SEE_ALL)
		if callback then
			callback()
		end
	end, { callback, catalogAnalytics, p })

	return ref, if callback then callback2 else nil
end

return useCatalogSortSeeAllLogging