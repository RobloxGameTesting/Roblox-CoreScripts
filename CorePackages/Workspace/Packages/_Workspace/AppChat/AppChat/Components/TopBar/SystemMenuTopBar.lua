local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ChatTopBarBase = require(script.Parent.ChatTopBarBase)
local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)
local createSystemMenuButton = require(AppChat.Components.SelectChatMembers.createSystemMenuButton)

local Roact = require(parent.Roact)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local SignalsReact = require(parent.SignalsReact)

local useSignalState = SignalsReact.useSignalState

local function SystemMenuTopBar(props)
	local screenName = props.screenName
	local navigation = props.navigation

	local topBarStore = GetTopBarStore(false)
	local screenTopBar = topBarStore.getScreenTopBar(screenName)
	local signalState = useSignalState(screenTopBar)

	local systemButtonEnabled = signalState.systemButtonEnabled
	local systemButtonActivated = signalState.systemButtonActivated
	local systemButtonText = signalState.systemButtonText or "Feature.Chat.Action.Add"

	local localizedStrings = useLocalization({
		systemButtonText = systemButtonText,
		networkErrorText = "Feature.Chat.Response.NetworkError",
		invalidParticipantText = "Feature.Chat.Toast.Error.InvalidUserSelected",
		cannotExpandToGroupChatActivePartyText = "Feature.Squads.Description.OneOnOneExpandedChatFeaturesActivePartyError",
	})

	local function renderRight()
		return createSystemMenuButton({
			localizedStrings = localizedStrings,
			isDisabled = not systemButtonEnabled,
			onActivated = systemButtonActivated,
		})
	end

	return Roact.createElement(ChatTopBarBase, {
		screenName = screenName,
		navigation = navigation,
		renderRight = renderRight,
	})
end

return SystemMenuTopBar