local HoldToPlay = script:FindFirstAncestor("HoldToPlay")
local parent = HoldToPlay.Parent

local React = require(parent.React)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local ButtonHoldStateEnum = FocusNavigationUtils.ButtonHoldStateEnum
local AppShortcutBarContext = require(parent.AppShortcutBar).AppShortcutBarContext

local HoldToPlayLoader = require(HoldToPlay.HoldToPlayLoader)

local function HoldToPlayLauncher(props)
	local dispatchButtonHoldStarted = AppShortcutBarContext.useDispatchButtonHoldStarted()
	local dispatchButtonHoldEnded = AppShortcutBarContext.useDispatchButtonHoldEnded()

	React.useEffect(function()
		if props.holdState == ButtonHoldStateEnum.JUST_PRESSED then
			dispatchButtonHoldStarted(FocusNavigationEventNameEnum.HoldToPlay, props.holdProgress)
		elseif props.holdState == ButtonHoldStateEnum.NOT_HELD then
			dispatchButtonHoldEnded(FocusNavigationEventNameEnum.HoldToPlay)
		end
	end, { props.holdState, props.holdProgress, dispatchButtonHoldStarted, dispatchButtonHoldEnded })

	local reportExperienceLaunched = React.useCallback(
		function(p: string?)
			props.reportExperienceLaunched(
				props.selectedEntry,
				props.referralSource,
				nil,
				props.launchContext,
				props.selectedIndex,
				p
			)
		end,
		{
			props.reportExperienceLaunched,
			props.selectedEntry,
			props.referralSource,
			props.selectedIndex,
			props.launchContext,
		}
	)

	local selectedNavigationUniverseId = props.selectedNavigationUniverseId
		or props.selectedEntry and props.selectedEntry.universeId
		or nil

	if
		selectedNavigationUniverseId
		and (props.holdState == ButtonHoldStateEnum.HOLDING or props.holdState == ButtonHoldStateEnum.COMPLETED)
	then
		return React.createElement(HoldToPlayLoader, {
			universeId = selectedNavigationUniverseId,
			shouldAttemptLaunch = props.holdState == ButtonHoldStateEnum.COMPLETED,
			reportExperienceLaunched = reportExperienceLaunched,
			onLaunched = props.cancelHold,
		})
	end
	return nil
end

return HoldToPlayLauncher