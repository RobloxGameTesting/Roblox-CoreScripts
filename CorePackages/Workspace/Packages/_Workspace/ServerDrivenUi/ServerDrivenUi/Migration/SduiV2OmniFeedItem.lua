local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local ArgCheck = require(parent.ArgCheck)
local DiscoveryTypes = require(parent.DiscoveryTypes)
local OmniFeedPropsKey = DiscoveryTypes.OmniFeedPropsKey
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint

local FIntLuaAppDelayImpressionsMaxUpdates = require(parent.SharedFlags).FIntLuaAppDelayImpressionsMaxUpdates

local SduiV2OmniFeedConstants = require(ServerDrivenUi.Migration.SduiV2OmniFeedConstants)

local function SduiV2OmniFeedItem(omniFeedPropsKeys)
	local omniFeedPropsKey = omniFeedPropsKeys[OmniFeedPropsKey]
	local appPage = omniFeedPropsKey.appPage
	ArgCheck.assert(appPage ~= nil, "appPage must exist")
	ArgCheck.assert(omniFeedPropsKeys.sortIndex ~= nil, "sortIndex must exist")
	ArgCheck.assert(
		omniFeedPropsKeys.feedItemKey ~= nil and omniFeedPropsKeys.feedItemKey ~= "",
		"feedItemKey must exist for V2 SDUI omni feed item"
	)

	local additionalAnalyticsData = React.useMemo(function()
		return { collectionPosition = omniFeedPropsKeys.sortIndex }
	end, { omniFeedPropsKeys.sortIndex })

	local extraLocalProps = React.useMemo(
		function()
			return {
				scrollViewPositionChangedSignal = omniFeedPropsKey.scrollViewPositionChangedSignal,
				verticalScrollingFrameRef = omniFeedPropsKey.verticalScrollingFrameRef,
				startRow = omniFeedPropsKey.feedItemStartRow,
				numUpdatesToDelayImpressions = FIntLuaAppDelayImpressionsMaxUpdates,
				selectionOrderBase = omniFeedPropsKey.selectionOrderBase,
				videoPlaybackContext = omniFeedPropsKey.videoPlaybackContext,
				index = omniFeedPropsKeys.sortIndex,
				collectionPosition = omniFeedPropsKeys.sortIndex,
			}
		end,
		{
			omniFeedPropsKey.scrollViewPositionChangedSignal,
			omniFeedPropsKey.verticalScrollingFrameRef,
			omniFeedPropsKey.feedItemStartRow,
			omniFeedPropsKey.selectionOrderBase,
			omniFeedPropsKey.videoPlaybackContext,
			omniFeedPropsKeys.sortIndex,
		}
	)

	return React.createElement(SduiFeatureEntryPoint, {
		appPage = appPage,
		configKey = SduiV2OmniFeedConstants.HomeConfigKey,
		identifier = omniFeedPropsKeys.feedItemKey,
		additionalAnalyticsData = additionalAnalyticsData,
		extraLocalProps = extraLocalProps,
		appCompositionEnabledOverride = omniFeedPropsKey.appCompositionEnabled == true,
		LayoutOrder = omniFeedPropsKeys.sortIndex,
		shouldDisplayError = false,
		shouldDisplayLoading = false,
	})
end

return React.memo(SduiV2OmniFeedItem)