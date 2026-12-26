local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SocialLibraries = require(AppChat.SocialLibraries)
local types = require(AppChat.types)

local AppChatNetworking = require(parent.AppChatNetworking)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo
local useCallback = React.useCallback
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useEffectOnMount = require(parent.RoactUtils).Hooks.useEffectOnMount
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useState = React.useState
local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatDetailsTelemetryEvents = require(AppChat.Components.ChatDetails.ChatDetailsTelemetryEvents)
local ChatDialogTelemetryLayer = require(AppChat.Telemetry.Layers.ChatDialogTelemetryLayer)

local ResponseIndicator = SocialLibraries.Components.ResponseIndicator

local LeaveGroupDialog = require(script.Parent.LeaveGroupDialog)
local RemovedConversation = require(AppChat.Conversations.Actions.RemovedConversation)

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled

local v = {
	isRooted = false,
	onModalClose = function() end,
	onLeaveSuccess = function() end,
	titleKey = "Feature.Chat.Heading.LeaveGroup",
	cancelKey = "Feature.Chat.Action.Stay",
	confirmKey = "Feature.Chat.Action.Leave",

	bodyKey = GetFFlagIsSquadEnabled() and "Feature.Chat.Message.LeaveGroup.V2" or "Feature.Chat.Message.LeaveGroup",
	failureTitleKey = "Feature.Chat.Heading.FailedToLeaveGroup",

	failureBodyKey = GetFFlagIsSquadEnabled() and "Feature.Chat.Message.FailedToLeaveGroup.V2"
		or "Feature.Chat.Message.FailedToLeaveGroup",
	failureButtonKey = "Feature.Chat.Action.Confirm",
}

function LeaveGroupDialogContainer(p)
	local joined = Cryo.Dictionary.join(v, p)
	local state, setState = useState(true)
	local state2, setState2 = useState(false)
	local displayFailed, setDisplayFailed = useState(false)
	local telemetry = useTelemetry(ChatDialogTelemetryLayer.Context)

	useEffectOnMount(function()
		telemetry.emit(ChatDetailsTelemetryEvents.LeaveGroupDialogRendered, {})
	end)

	local dispatch = useDispatch()
	local callback = useCallback(function(a, b)
		return dispatch(AppChatNetworking.rodux.RemoveUserFromConversation.API(b, a))
	end, { dispatch })

	local result = useSelector(function(p)
		local conversation = p.ChatAppReducer.Conversations[joined.conversationId] or {
			title = nil,
			hasGroupUp = nil,
		}

		return {
			localUserId = p.LocalUserId,
			conversationTitle = conversation.title,
			hasGroupUp = if GetFFlagIsSquadEnabled() then conversation.hasGroupUp else nil,
		}
	end)

	local onActivated = useCallback(function(): boolean
		setState2(true)
		setState(false)
		telemetry.emit(ChatDetailsTelemetryEvents.LeaveGroupDialogLeaveClicked, {})

		if joined.conversationId then
			callback(result.localUserId, joined.conversationId)
				:andThen(function()
					if joined.isRooted then
						dispatch(RemovedConversation(joined.conversationId))
					end
					joined.onModalClose()
					joined.onLeaveSuccess()
				end)
				:catch(function()
					setState2(false)
					setState(true)
					setDisplayFailed(true)
				end)
		end

		return true
	end, {
		result.localUserId,
		result.hasGroupUp,
		joined.conversationId,
		joined.isRooted,
		joined.onModalClose,
		joined.onLeaveSuccess,
		dispatch,
		callback,
		telemetry,
	})

	local onModalClose = useCallback(function(...)
		telemetry.emit(ChatDetailsTelemetryEvents.LeaveGroupDialogStayClicked, {})
		joined.onModalClose(...)
	end, { joined.onModalClose, joined.conversationId, telemetry })

	local localization = useLocalization({
		titleText = joined.titleKey,
		cancelText = joined.cancelKey,
		confirmText = joined.confirmKey,
		bodyText = joined.bodyKey,

		failureTitleText = joined.failureTitleKey,
		failureBodyText = { joined.failureBodyKey, CONVERSATION_TITLE = result.conversationTitle },
		failureButtonText = joined.failureButtonKey,
	})

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		LeaveGroupDialog = state and React.createElement(
			LeaveGroupDialog,
			Cryo.Dictionary.join(joined, localization, result, {
				onActivated = onActivated,
				displayFailed = displayFailed,
				onModalClose = onModalClose,
			})
		),

		ResponseIndicator = state2 and React.createElement(ResponseIndicator, {
			soakAreaColor3 = Color3.fromRGB(25, 25, 25),
			soakAreaTransparency = 0.8,
		}),
	})
end

return memo(LeaveGroupDialogContainer)