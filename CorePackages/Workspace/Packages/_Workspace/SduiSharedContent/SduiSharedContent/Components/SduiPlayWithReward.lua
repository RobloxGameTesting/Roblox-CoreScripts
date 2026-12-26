local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local Navigation = require(parent.Navigation)
local React = require(parent.React)
local PlayWithRewardComponent = require(parent.PlayWithRewardComponent)
local GamePlayButton = require(parent.GamePlayButton)
local SduiCoreSystem = require(parent.SduiCoreSystem)

local playWithRewardComponent = PlayWithRewardComponent.PlayWithRewardComponent
local usePlayWithRewardData = PlayWithRewardComponent.usePlayWithRewardData
local usePlayButtonState = GamePlayButton.usePlayButtonState
local PlayButtonStates = GamePlayButton.PlayButtonStates
local useNavigationFocus = Navigation.useNavigationFocus
local getSduiClientPageScope = SduiCoreSystem.getSduiClientPageScope

local function SduiPlayWithReward(props)
	local navigationFocus = useNavigationFocus()
	local shouldFetch, setShouldFetch = React.useState(false)

	local networking = props.sduiContext
		and props.sduiContext.dependencies
		and props.sduiContext.dependencies.networking
	local playButtonState = usePlayButtonState(networking, props.universeId)
	local isPlayable = playButtonState.playButtonState == PlayButtonStates.Playable

	React.useEffect(function()
		if navigationFocus then
			setShouldFetch(true)
		end
	end, { navigationFocus })

	local playWithRewardData = usePlayWithRewardData({
		universeId = props.universeId,
		shouldFetch = shouldFetch,
		onFetchDispatched = function()
			setShouldFetch(false)
		end,
	})
	local playWithRewardData2 = playWithRewardData.playWithRewardData
	local showPlayWithReward = playWithRewardData.showPlayWithReward
	local v = isPlayable and showPlayWithReward and playWithRewardData2
	local v2 = playButtonState.playButtonState ~= PlayButtonStates.Loading and playWithRewardData2 and not v
	local configKey = props.sduiContext and props.sduiContext.configKey

	React.useEffect(function()
		if not configKey or not v2 then
			return
		end
		getSduiClientPageScope(configKey).set("filterPlayWithReward", true)
	end, { configKey, v2 })

	if not v then
		return nil
	end

	return React.createElement(playWithRewardComponent, {
		universeId = props.universeId,
		placeId = props.placeId,
		placeIdOverride = props.placeIdOverride,
		experienceJoinData = props.experienceJoinData,
		flowId = playWithRewardData2.flowId,
		fetchedUniverseId = playWithRewardData2.universeId,
		isAdDataExpected = playWithRewardData2.isAdDataExpected,
		playWithRewardAdData = playWithRewardData2.adData,
		useLargerStyles = props.useLargerStyles,
		layoutOrder = props.layoutOrder,
	})
end

return React.memo(SduiPlayWithReward)