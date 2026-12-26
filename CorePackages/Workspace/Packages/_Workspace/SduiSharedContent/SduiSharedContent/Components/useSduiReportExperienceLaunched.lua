local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent
local React = require(parent.React)

local SduiCoreSystem = require(parent.SduiCoreSystem)

local sduiReportGamePlayIntent = require(script.Parent.sduiReportGamePlayIntent)
local HoverTileCoordinator = require(parent.GameTile).HoverTileCoordinator
local FFlagSduiResetHoverOnExperienceLaunch = require(parent.SharedFlags).FFlagSduiResetHoverOnExperienceLaunch

local function useSduiReportExperienceLaunched(
	sduiContext,
	analyticsContext,
	universeId: string,
	placeId: string?,
	rootPlaceId: string?,
	appliedFilters,
	launchData: string?
)
	local eventIngest = sduiContext.dependencies.eventIngest
	local sessionService = sduiContext.dependencies.sessionService

	return React.useCallback(
		function(actionType: string?)
			if FFlagSduiResetHoverOnExperienceLaunch then
				HoverTileCoordinator.default:reset()
			end

			sduiReportGamePlayIntent({
				sduiContext = sduiContext,
				analyticsContext = analyticsContext,
				universeId = universeId,
				placeId = placeId,
				rootPlaceId = rootPlaceId,
				appliedFilters = appliedFilters,
				launchData = launchData,
				actionType = actionType,
			})
		end,
		{
			eventIngest,
			analyticsContext,
			universeId,
			placeId,
			rootPlaceId,
			appliedFilters,
			launchData,
			sessionService,
			sduiContext,
		}
	)
end

return useSduiReportExperienceLaunched