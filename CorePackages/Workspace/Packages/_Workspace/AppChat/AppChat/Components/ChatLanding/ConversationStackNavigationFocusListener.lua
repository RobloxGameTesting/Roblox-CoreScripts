local AppChat = script:FindFirstAncestor("AppChat")
local EnumScreens = require(AppChat.EnumScreens)
local parent = AppChat.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local RoactUtils = require(parent.RoactUtils)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local mutedError = require(parent.Loggers).mutedError

local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local getFirstFocusableDescendant = FocusNavigationUtils.getFirstFocusableDescendant
local flushPendingActivationOnFocus = FocusNavigationUtils.flushPendingActivationOnFocus
local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)

local FFlagAppChatDebounceConversationFocusActivation = require(AppChat.Flags.FFlagAppChatDebounceConversationFocusActivation)

local SquadExternalContractContext = SquadExternalContractProvider.SquadExternalContractContext
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType
local leaveSquad = require(parent.SquadsCore.Thunks).leaveSquad
local useCurrentSquadParentChannelId = require(parent.SquadsCore.Hooks).useCurrentSquadParentChannelId

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local v = {
	[Enum.KeyCode.ButtonX] = FocusNavigationEventNameEnum.SquadJoin,
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function ConversationStackNavigationFocusListener(props)
	local dispatch = useDispatch()
	local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local currentSquadParentChannelId = useCurrentSquadParentChannelId()

	local callback = React.useCallback(function(object)
		local childNavigation = props.navigation.getChildNavigation("ConversationStackNavigator")

		if focusNavigation and childNavigation and childNavigation.state.index == 1 then
			local value = focusNavigation.focusedGuiObject:getValue()

			if value ~= nil and value:IsDescendantOf(props.rightContainerRef.current) then
				if
					FFlagAppChatConsoleFocusFixes
					and props.conversationPanelRef.current
					and value:IsDescendantOf(props.conversationPanelRef.current)
					and props.conversationTopBarRef.current
				then
					local firstFocusableDescendant = getFirstFocusableDescendant(props.conversationTopBarRef.current)
					if firstFocusableDescendant then
						focusNavigation:focusGuiObject(firstFocusableDescendant, true)
						object:cancel()
						return
					end
				end

				focusNavigation:focusGuiObject(props.leftContainerRef.current, true)
				object:cancel()
			end
		end
	end, {
		props.navigation,
		props.leftContainerRef,
		props.rightContainerRef,
		props.conversationTopBarRef,
		props.conversationPanelRef,
		focusNavigation,
	})

	local callback2 = React.useCallback(function(object)
		local function joinConversationSquad(conversationId: string)
			if currentSquadParentChannelId == nil or currentSquadParentChannelId == conversationId then
				props.navigation.navigate(EnumScreens.SquadLobby, { conversationId = conversationId })
			else
				dispatch(leaveSquad(SquadPromptType.JoinAnotherSquad, squadExternalContract.setSquadPrompt, function()
					props.navigation.navigate(EnumScreens.SquadLobby, { conversationId = conversationId })
				end, squadExternalContract.squadLocation, true))
			end
		end

		local childNavigation = props.navigation.getChildNavigation("ConversationStackNavigator")
		if childNavigation and childNavigation.state.index == 1 then
			if FFlagAppChatDebounceConversationFocusActivation then
				local conversationId = flushPendingActivationOnFocus()
				if conversationId ~= nil then
					joinConversationSquad(conversationId)
					object:cancel()
					return
				end
			end

			local route = childNavigation.state.routes[1]
			if route.routeName == EnumScreens.ChatConversation and route.params then
				local conversationId = route.params.conversationId
				if conversationId then
					joinConversationSquad(conversationId)
					object:cancel()
				else
					mutedError("ConversationStackNavigationFocusListener: Missing conversationId for ChatConversation.")
				end
			else
				mutedError(
					"ConversationStackNavigationFocusListener: Found" .. tostring(route.routeName) .. " at root."
				)
			end
		end
	end, {
		currentSquadParentChannelId,
		dispatch,
		props.navigation,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.squadLocation,
	})

	local result = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(callback),
			},
			[FocusNavigationEventNameEnum.SquadJoin] = {
				handler = InputHandlers.onRelease(callback2),
			},
		}
	end, { callback, callback2 })

	local eventMap = ReactFocusNavigation.useEventMap(v)
	local ref = ReactFocusNavigation.useEventHandlerMap(result, eventMap)

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ref = ref,
	}, props.children)
end

return ConversationStackNavigationFocusListener