local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local populateUserWithState = require(AppChat.Users.populateUserWithState)
local types = require(AppChat.types)
local useProfileName = require(AppChat.Hooks.useProfileName)

local AppChatNetworking = require(parent.AppChatNetworking)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo
local useCallback = React.useCallback
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useState = React.useState

local RemoveUserDialogLayout = require(script.Parent.RemoveUserDialogLayout)

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local FFlagAppChatShowRemovedGroupMemberName = require(AppChat.Flags.FFlagAppChatShowRemovedGroupMemberName)

local v = {
	participantId = nil,
	onModalClose = function() end,
	titleKey = "Feature.Chat.Action.RemoveUser",

	messageKey = GetFFlagIsSquadEnabled() and "Feature.Chat.Message.RemoveUser.V2" or "Feature.Chat.Message.RemoveUser",
	cancelTitleKey = "Feature.Chat.Action.Cancel",
	confirmationTitleKey = "Feature.Chat.Action.Remove",
	failureTitleKey = "Feature.Chat.Heading.FailedToRemoveUser",

	failureBodyKey = GetFFlagIsSquadEnabled() and "Feature.Chat.Message.FailedToRemoveUser.V2"
		or "Feature.Chat.Message.FailedToRemoveUser",
	failureButtonKey = "Feature.Chat.Action.Confirm",
}

function RemoveUserDialogContainer(p)
	local joined = Cryo.Dictionary.join(v, p)
	local isModalVisible, setIsModalVisible = useState(true)
	local isLoading, setIsLoading = useState(false)
	local displayFailed, setDisplayFailed = useState(false)

	local dispatch = useDispatch()
	local callback = useCallback(function(a, b)
		return dispatch(AppChatNetworking.rodux.RemoveUserFromConversation.API(b, a))
	end, { dispatch })

	local combinedName
	if FFlagAppChatShowRemovedGroupMemberName then
		combinedName = useProfileName(joined.participantId).combinedName
	end

	local v2 = if combinedName ~= nil then { names = { combinedName = combinedName } } else nil

	local result = useSelector(function(p)
		local conversation = p.ChatAppReducer.Conversations[joined.conversationId] or { title = nil }
		local user = p.Users[joined.participantId]

		return {
			conversationTitle = conversation.title,
			targetUser = populateUserWithState(p, user, v2),
		}
	end)

	local v3 = FFlagAppChatShowRemovedGroupMemberName
		and result.targetUser.displayName == ""
		and "Feature.Squads.Description.RemoveFromChat"
		or joined.messageKey

	local onActivated = useCallback(function(): boolean
		setIsLoading(true)
		setIsModalVisible(false)

		local conversationId = joined.conversationId
		if conversationId then
			callback(joined.participantId, conversationId)
				:andThen(function()
					joined.onModalClose()
				end)
				:catch(function()
					setIsLoading(false)
					setIsModalVisible(true)
					setDisplayFailed(true)
				end)
		end

		return true
	end, { joined.participantId, joined.conversationId })

	local localization = useLocalization({
		titleText = joined.titleKey,
		bodyText = {
			v3,
			USERNAME = result.targetUser.displayName,
		},
		cancelText = joined.cancelTitleKey,
		confirmText = joined.confirmationTitleKey,
		failureTitleText = "Feature.Chat.Heading.FailedToRemoveUser",

		failureBodyText = {
			joined.failureBodyKey,
			USERNAME = result.targetUser.displayName,
			CONVERSATION_TITLE = result.conversationTitle,
		},
		failureButtonText = "Feature.Chat.Action.Confirm",
	})

	return React.createElement(
		RemoveUserDialogLayout,
		Cryo.Dictionary.join(joined, localization, result, {
			onActivated = onActivated,
			displayFailed = displayFailed,
			isModalVisible = isModalVisible,
			isLoading = isLoading,
		})
	)
end

return memo(RemoveUserDialogContainer)