local HttpService = game:GetService("HttpService")

local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local sendUnifiedEventLog = AvatarExperienceAnalytics.sendUnifiedEventLog
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface
local FFlagAXSearchTrendingChipLogging = AvatarExperienceFlags.FFlagAXSearchTrendingChipLogging

local useTrendingSearchQueries = require(script.Parent.useTrendingSearchQueries)

local function useTrendingSearchTermsWidgetProps(props)
	local trendingSearchQueries = useTrendingSearchQueries()

	if FFlagAXSearchTrendingChipLogging then
		React.useEffect(function()
			for rank, keyword in trendingSearchQueries do
				sendUnifiedEventLog({
					action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_IMPRESSION,
					surface = UnifiedLoggingSurface.SEARCH_LANDING_PAGE,
					elementName = "TRENDING_SEARCH_CHIP",
					elementMetadata = HttpService:JSONEncode({
						keyword = keyword,
						rank = tostring(rank),
					}),
				})
			end
		end, { trendingSearchQueries })
	end

	local chips

	if FFlagAXSearchTrendingChipLogging then
		local callback = React.useCallback(function(keyword: string, rank: number)
			sendUnifiedEventLog({
				action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
				surface = UnifiedLoggingSurface.SEARCH_LANDING_PAGE,
				elementName = "TRENDING_SEARCH_CHIP",
				elementMetadata = HttpService:JSONEncode({
					keyword = keyword,
					rank = tostring(rank),
				}),
			})
			props.onSubmitSearch(keyword)
		end, { props.onSubmitSearch })

		chips = React.useMemo(function()
			local result = {}
			for k, text in trendingSearchQueries do
				result[k] = {
					text = text,
					onActivated = function()
						callback(text, k)
					end,
				}
			end
			return result
		end, { trendingSearchQueries, callback })
	else
		chips = React.useMemo(function()
			local result = {}
			for k, text in trendingSearchQueries do
				result[k] = {
					text = text,
					onActivated = function()
						props.onSubmitSearch(text)
					end,
				}
			end
			return result
		end, { trendingSearchQueries, props.onSubmitSearch })
	end

	return { chips = chips }
end

return useTrendingSearchTermsWidgetProps