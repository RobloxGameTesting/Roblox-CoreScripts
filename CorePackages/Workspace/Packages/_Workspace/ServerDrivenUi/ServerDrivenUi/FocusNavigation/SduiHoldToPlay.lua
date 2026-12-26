local GuiService = game:GetService("GuiService")
local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Responsive = require(parent.Responsive)
local GetInputModeStore = Responsive.GetInputModeStore
local HoldToPlay = require(parent.HoldToPlay)
local Constants = HoldToPlay.Constants
local AppShortcutBarContext = require(parent.AppShortcutBar).AppShortcutBarContext
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useButtonHold = FocusNavigationUtils.useButtonHold
local ButtonHoldStateEnum = FocusNavigationUtils.ButtonHoldStateEnum
local GamePlayButton = require(parent.GamePlayButton)
local useOnPlayButtonCallback = GamePlayButton.useOnPlayButtonCallback
local usePlayButtonState = GamePlayButton.usePlayButtonState
local PlayButtonStates = GamePlayButton.PlayButtonStates
local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local SetGamePlaySession = RobloxAppSessionization.SetGamePlaySession
local SessionType = RobloxAppSessionization.SessionType
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local HoldToPlayLauncher = DiscoveryAnalytics.Constants.Context.HoldToPlayLauncher

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiFocusNavActions = require(ServerDrivenUi.FocusNavigation.SduiFocusNavActions)
local SduiSharedContent = require(parent.SduiSharedContent)
local useSduiReportExperienceLaunched = SduiSharedContent.useSduiReportExperienceLaunched
local FFlagLuaAppSduiGameTileLaunchData = require(parent.SharedFlags).FFlagLuaAppSduiGameTileLaunchData

local function SduiHoldToPlay(props)
	local dependencies = props.sduiContext.dependencies
	local networking = dependencies.networking
	local sessionService = dependencies.sessionService
	local ref = React.useRef(nil)
	local buttonHold = useButtonHold(Constants.SIGNAL_HOLD_INTENT_SECONDS, Constants.SIGNAL_HOLD_COMPLETE_SECONDS)

	local flag = buttonHold.holdState == ButtonHoldStateEnum.HOLDING
		or buttonHold.holdState == ButtonHoldStateEnum.JUST_PRESSED
		or buttonHold.holdState == ButtonHoldStateEnum.COMPLETED
	local flag2 = buttonHold.holdState == ButtonHoldStateEnum.COMPLETED

	local dispatchButtonHoldStarted = AppShortcutBarContext.useDispatchButtonHoldStarted()
	local dispatchButtonHoldEnded = AppShortcutBarContext.useDispatchButtonHoldEnded()

	local guiObject = React.useMemo(function()
		if props.guiObject then
			return props.guiObject
		end
		return GuiService.SelectedCoreObject
	end, { props.guiObject })

	local flag3 = buttonHold.holdState == ButtonHoldStateEnum.HOLDING
		or buttonHold.holdState == ButtonHoldStateEnum.COMPLETED

	React.useEffect(
		function()
			if flag3 then
				local lastInputType = GetInputModeStore(false).getLastInputType(false)

				if props.setDisabledForHold and lastInputType == Responsive.Input.Directional then
					props.setDisabledForHold(true)
				end
			end
			return function()
				if props.setDisabledForHold then
					props.setDisabledForHold(false)
				end
			end
		end,
		{
			flag3,
			props.setDisabledForHold,
		}
	)

	React.useEffect(function()
		if not ref.current and flag then
			ref.current = true
			dispatchButtonHoldStarted(FocusNavigationEventNameEnum.HoldToPlay, buttonHold.holdProgress)
		elseif ref.current and not flag then
			dispatchButtonHoldEnded(FocusNavigationEventNameEnum.HoldToPlay)
			ref.current = false
		end
	end, { flag, buttonHold.holdProgress, dispatchButtonHoldStarted, dispatchButtonHoldEnded })

	local playButtonState = usePlayButtonState(networking, props.universeId)
	local onPlayButtonCallback = useOnPlayButtonCallback(
		props.universeId,
		nil,
		HoldToPlayLauncher,
		nil,
		nil,
		if FFlagLuaAppSduiGameTileLaunchData then props.experienceJoinData else nil,
		if FFlagLuaAppSduiGameTileLaunchData then props.placeIdOverride else nil
	)
	local sduiReportExperienceLaunched = useSduiReportExperienceLaunched(
		props.sduiContext,
		props.analyticsContext,
		props.universeId,
		if FFlagLuaAppSduiGameTileLaunchData and props.placeIdOverride then props.placeIdOverride else props.placeId,
		if FFlagLuaAppSduiGameTileLaunchData and props.placeIdOverride then props.placeId else nil,
		nil,
		if FFlagLuaAppSduiGameTileLaunchData and props.experienceJoinData then props.experienceJoinData.launchData else nil
	)

	React.useEffect(
		function()
			if flag2 then
				local playButtonState2 = playButtonState.playButtonState
				SetGamePlaySession(sessionService, SessionType.StructuralIdentifier.GamePlayFromHoldToPlay, true)
				onPlayButtonCallback(playButtonState2, sduiReportExperienceLaunched)
				if buttonHold.cancelHold and playButtonState2 == PlayButtonStates.Playable then
					buttonHold.cancelHold()
				end
			end
		end,
		{
			flag2,
			buttonHold.cancelHold,
			playButtonState.playButtonState,
			sessionService,
			sduiReportExperienceLaunched,
			onPlayButtonCallback,
		}
	)

	local focusNavActions = React.useMemo(function()
		return {
			keys = { [Enum.KeyCode.ButtonA] = FocusNavigationEventNameEnum.HoldToPlay },
			events = {
				[FocusNavigationEventNameEnum.HoldToPlay] = { handler = buttonHold.eventHandler },
			},
		}
	end, { buttonHold.eventHandler })

	return React.createElement(SduiFocusNavActions, {
		focusNavActions = focusNavActions,
		guiObject = guiObject,
	})
end

return React.memo(SduiHoldToPlay)