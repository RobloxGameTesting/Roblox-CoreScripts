local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local SocialLibraries = require(AppChat.SocialLibraries)
local memo = React.memo
local useCallback = React.useCallback
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useState = React.useState
local useLocalization = require(parent.Localization).Hooks.useLocalization
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local AppChatNetworking = require(parent.AppChatNetworking)
local ResponseStatus = AppChatNetworking.Constants.ResponseStatus

local ResponseIndicator = SocialLibraries.Components.ResponseIndicator

local EditChatGroupNameDialog = require(script.Parent.EditChatGroupNameDialog)
local InputDialogContainer = require(AppChat.Components.Common.InputDialog.InputDialogContainer)
local FFlagAppChatFoundationGroupNameDialog = require(AppChat.Flags.FFlagAppChatFoundationGroupNameDialog)

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled

local Logger = require(AppChat.Logger)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local AppFocusRoot = FocusNavigationUtils.AppFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local InputHandlers = require(parent.InputHandlers)

local function logRenameError(message: string) -- 3 equivalent calls inferred from this helper
	if FFlagAppChatFoundationGroupNameDialog then
		Logger:error(message)
	else
		Logger.error(message)
	end
end

local functions = {
	Success = function() -- 1 equivalent call inferred from this helper
		return { visible = false, isLoading = false, warningTextKey = nil }
	end,

	Moderated = function() -- 1 equivalent call inferred from this helper
		return {
			visible = true,
			isLoading = false,
			warningTextKey = GetFFlagIsSquadEnabled() and "Feature.Chat.Response.ChatNameFullyModerated.V2"
				or "Feature.Chat.Response.ChatNameFullyModerated",
		}
	end,

	Default = function(p, inputBox)
		return {
			visible = true,
			isLoading = false,
			warningTextKey = {
				GetFFlagIsSquadEnabled() and "Feature.Chat.Message.FailedToRenameConversation.V2"
					or "Feature.Chat.Message.FailedToRenameConversation",

				EXISTING_NAME = p,
				NEW_NAME = inputBox,
			},
		}
	end,
	Waiting = function() -- 1 equivalent call inferred from this helper
		return { visible = true, isLoading = true }
	end,
}

local v = {
	onModalClose = function() end,

	titleKey = GetFFlagIsSquadEnabled() and "Feature.Chat.Label.GroupName" or "Feature.Chat.Label.ChatGroupName",
	cancelTitleKey = "Feature.Chat.Action.Cancel",
	confirmationTitleKey = "Feature.Chat.Action.Save",
	placeholderTextKey = GetFFlagIsSquadEnabled() and "Feature.Chat.Description.NameGroup"
		or "Feature.Chat.Description.NameGroupChat",
}

function EditChatGroupNameDialogContainer(p)
	local joined = Cryo.Dictionary.join(v, p)
	local state, setState = useState({
		visible = true,
		isLoading = false,
	})

	local dispatch = useDispatch()
	local callback = useCallback(function(a, b)
		return dispatch(AppChatNetworking.rodux.UpdateConversationTitle.API(a, b))
	end, { dispatch })

	local result = useSelector(function(p)
		local conversationId = joined.conversationId
		local conversation = p.ChatAppReducer.Conversations[conversationId]

		local title = ""

		if conversation and not conversation.isDefaultTitle then
			title = conversation.title
		end

		return title
	end)

	local onActivated = useCallback(function(p): boolean
		if joined.conversationId then
			setState(functions.Waiting()) -- inferred equivalent call
			callback(joined.conversationId, p.InputBox)
				:andThen(function(p2)
					if
						not (
							p2
							and p2.responseBody
							and p2.responseBody.conversations
							and p2.responseBody.conversations[1]
						)
					then
						logRenameError("Conversation rename response is invalid.") -- inferred equivalent call

						setState((functions.Default(result, p.InputBox)))
					elseif p2.responseBody.conversations[1].status == ResponseStatus.SUCCESS then
						setState(functions.Success()) -- inferred equivalent call
						joined.onModalClose()
					elseif p2.responseBody and p2.responseBody.conversations[1].status == ResponseStatus.MODERATED then
						logRenameError("Conversation rename was moderated.") -- inferred equivalent call

						setState(functions.Moderated()) -- inferred equivalent call
					else
						logRenameError("Conversation rename request failed.") -- inferred equivalent call

						setState((functions.Default(result, p.InputBox)))
					end
				end)
				:catch(function(_)
					setState((functions.Default(result, p.InputBox)))
				end)
		end

		return true
	end, { joined.conversationId, result })

	local customEventHandlers = React.useMemo(function()
		local byNavigateBack = {}

		byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(function(object)
				joined.onModalClose()
				object:cancel()
			end),
		}
		return byNavigateBack
	end, { joined.onModalClose })

	local localization = useLocalization({
		titleText = joined.titleKey,
		placeholderText = joined.placeholderTextKey,
		cancelText = joined.cancelTitleKey,
		confirmText = joined.confirmationTitleKey,
		warningText = state.warningTextKey,
	})

	if FFlagAppChatFoundationGroupNameDialog then
		if not state.visible then
			return nil
		end

		return React.createElement(InputDialogContainer, {
			titleText = localization.titleText,
			placeholderText = localization.placeholderText,
			cancelText = localization.cancelText,
			confirmText = localization.confirmText,
			warningText = localization.warningText,
			inputText = result,
			maxCharacters = 150,
			maxUtf16Units = 300,
			isLoading = state.isLoading,
			onActivated = onActivated,
			onModalClose = joined.onModalClose,
		})
	end

	local children = React.createElement(React.Fragment, nil, {
		responseIndicator = state.isLoading and React.createElement(ResponseIndicator, {
			soakAreaColor3 = Color3.fromRGB(25, 25, 25),
			soakAreaTransparency = 0.8,
		}),

		dialog = state.visible and React.createElement(
			EditChatGroupNameDialog,
			Cryo.Dictionary.join(joined, localization, {
				onActivated = onActivated,
				inputText = result,
				conversationTitle = result,
			})
		),
	})

	return React.createElement(AppFocusRoot, {
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isIsolated = true,
		isAutoFocusRoot = true,
		isFocusable = true,
		customEventHandlers = customEventHandlers,
	}, children)
end

return memo(EditChatGroupNameDialogContainer)