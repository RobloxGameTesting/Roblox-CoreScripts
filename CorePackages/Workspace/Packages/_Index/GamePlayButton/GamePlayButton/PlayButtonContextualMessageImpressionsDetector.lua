local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent
local React = require(parent.React)
local Impressions = require(parent.Impressions)
local ScreenSizeImpressionsTracker = Impressions.ScreenSizeImpressionsTracker
local useImpressionsTagger = Impressions.useImpressionsTagger
local AppCommonLib = require(parent.AppCommonLib)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local PlayabilityRodux = require(parent.PlayabilityRodux)

local sendPlayButtonContextualMessageImpressionEvent = DiscoveryAnalytics.Events.sendPlayButtonContextualMessageImpressionEvent

local function PlayButtonContextualMessageImpressionsDetector(props)
	local playabilityStatus = props.playabilityStatus and props.playabilityStatus.playabilityStatus
	local impressionsTag = `PLAY_BUTTON_CONTEXTUAL_MESSAGE_{props.universeId}_{playabilityStatus}`

	useImpressionsTagger(props.containerRef, impressionsTag, 1)

	local sendImpressions = React.useCallback(
		function(list)
			if #list == 0 then
				return
			end
			sendPlayButtonContextualMessageImpressionEvent({
				universeId = props.universeId,
				playabilityStatus = playabilityStatus,
				contextualMessage = props.contextualMessage,
			}, props.pageContext)
		end,
		{
			props.universeId,
			props.pageContext,
			playabilityStatus,
			props.contextualMessage,
		}
	)

	if not props.contextualMessage or props.contextualMessage == "" then
		return nil
	end

	return React.createElement(ScreenSizeImpressionsTracker, {
		pageContext = props.pageContext,
		impressionsTag = impressionsTag,
		scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
		sendImpressions = sendImpressions,
		ignoreBottomInset = true,
	})
end

return PlayButtonContextualMessageImpressionsDetector