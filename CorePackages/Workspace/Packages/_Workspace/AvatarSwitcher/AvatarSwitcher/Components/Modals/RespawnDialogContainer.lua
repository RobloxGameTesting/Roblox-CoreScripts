local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local ReactUtils = require(parent.ReactUtils)
local useEventConnection = ReactUtils.useEventConnection
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local sendAXCounterV2 = AvatarExperienceAnalytics.sendAXCounterV2

local RespawnChoiceDialog = require(AvatarSwitcher.Components.Modals.RespawnChoiceDialog)
local RespawnLaterDialog = require(AvatarSwitcher.Components.Modals.RespawnLaterDialog)
local getAvatarSwitcherStore = require(AvatarSwitcher.Stores.getAvatarSwitcherStore)
local respawnAvatar = require(AvatarSwitcher.Utils.respawnAvatar)
local Constants = require(AvatarSwitcher.Constants)

local FFlagAvatarSwitcherCounters = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherCounters

local function RespawnDialogContainer(props)
	local signalState = SignalsReact.useSignalState(getAvatarSwitcherStore)
	local signalState2 = SignalsReact.useSignalState(signalState.getRespawnPromptShown)

	local respawnEnabled, setRespawnEnabled = React.useState(function()
		local respawnBehaviour = props.getRespawnBehaviour()
		return respawnBehaviour
	end)
	useEventConnection(props.respawnBehaviorChangedEvent.Event, setRespawnEnabled, {})

	local onConfirm = React.useCallback(function()
		signalState.toggleRespawnPrompt(false)
		props.toggleWindow()
		if FFlagAvatarSwitcherCounters then
			sendAXCounterV2(Constants.Counters.ConfirmRespawn)
		end
		signalState.switchAvatar()
		respawnAvatar(props.getRespawnBehaviour)
	end, { props.getRespawnBehaviour, props.toggleWindow })

	local onDefer = React.useCallback(function()
		signalState.toggleRespawnPrompt(false)
		props.toggleWindow()
		if FFlagAvatarSwitcherCounters then
			sendAXCounterV2(Constants.Counters.DeferRespawn, { respawnEnabled = tostring(respawnEnabled) })
		end
		signalState.switchAvatar()
	end, { props.toggleWindow })

	local onClose = React.useCallback(function()
		if FFlagAvatarSwitcherCounters then
			sendAXCounterV2(Constants.Counters.CancelSwitchAvatar)
		end
		signalState.toggleRespawnPrompt(false)
	end, {})

	return React.createElement(React.Fragment, nil, {
		RespawnChoiceDialog = signalState2 and respawnEnabled and React.createElement(RespawnChoiceDialog, {
			onConfirm = onConfirm,
			onDefer = onDefer,
			onClose = onClose,
		}),
		RespawnLaterDialog = signalState2 and not respawnEnabled and React.createElement(RespawnLaterDialog, {
			onDefer = onDefer,
			onClose = onClose,
		}),
	})
end

return RespawnDialogContainer