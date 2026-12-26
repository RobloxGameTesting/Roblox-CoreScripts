local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local SharedFlags = require(parent.SharedFlags)
local SquadExternalContractProvider = require(parent.SquadsCore.SquadExternalContractProvider)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization

local ChatConversationTelemetryLayer = require(AppChat.Telemetry.Layers.ChatConversationTelemetryLayer)
local ConversationActionType = require(AppChat.Analytics.Enums.ConversationActionType)
local useTelemetry = require(AppChat.Telemetry.useTelemetry)

local ChatConversationTelemetryEvents = require(script.Parent.ChatConversationTelemetryEvents)

local leaveSquad = require(parent.SquadsCore.Thunks).leaveSquad
local SquadPromptType = require(parent.SquadsCore.Enums).SquadPromptType
local useCurrentSquadId = require(parent.SquadsCore.Hooks).useCurrentSquadId
local useCurrentSquadParentChannelId = require(parent.SquadsCore.Hooks).useCurrentSquadParentChannelId
local SquadExternalContractContext = SquadExternalContractProvider.SquadExternalContractContext
local EventNames = require(parent.SquadsCore.EventNames)

local ScheduledSquadSheet = require(parent.Squads.ScheduledSquadSheet)
local ScheduledSquadActionEnum = require(parent.Squads.Enums).ScheduledSquadActionEnum
local ScheduledSquadActionSourceEnum = require(parent.Squads.Enums).ScheduledSquadActionSourceEnum
local SquadButtonClickIntentionEnum = require(parent.Squads.Enums).SquadButtonClickIntentionEnum
local SquadButtonSourceEnum = require(parent.Squads.Enums).SquadButtonSourceEnum

local IconName = Foundation.Enums.IconName
local Menu = Foundation.Menu
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local useTokens = Foundation.Hooks.useTokens

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useAppFocusRoot = FocusNavigationUtils.useAppFocusRoot

local FFlagPartyDevAPIToRespectThirdPartySettingsEnabled = SharedFlags.FFlagPartyDevAPIToRespectThirdPartySettingsEnabled

local function fn(props)
	local telemetry = useTelemetry(ChatConversationTelemetryLayer.Context)
	local dispatch = useDispatch()
	local tokens = useTokens()
	local localization = useLocalization({
		joinParty = "Feature.Squads.Label.JoinParty",
		moreText = "CommonUI.Features.Label.More",
		scheduleAParty = "Feature.Squads.Action.ScheduleAParty",
		startParty = "Feature.Squads.Label.StartParty",
		viewParty = "Feature.Squads.Label.ViewParty",
	})
	local squadId = useCurrentSquadId()
	local currentSquadParentChannelId = useCurrentSquadParentChannelId()
	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local v = not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or squadExternalContract.useIsChatEnabled()

	local isOpen, setIsOpen = React.useState(false)
	local state, setState = React.useState(false)
	local isOpen2, setIsOpen2 = React.useState(props.tooltipText and props.tooltipText ~= "")

	local ref = React.useRef(nil)

	local customEventHandlers = React.useMemo(function()
		local byNavigateBack = {}
		byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(function(p)
				p.cancelled = true
				setState(false)
			end),
		}
		return byNavigateBack
	end, { setState })

	local appFocusRoot = useAppFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
		isFocusable = state,
		customEventHandlers = customEventHandlers,
	})

	local ref2 = React.useCallback(function(current)
		ref.current = current
		if type(appFocusRoot) == "function" then
			appFocusRoot(current)
		end
	end, { appFocusRoot })

	React.useEffect(function()
		if ref and ref.current then
			ref.current.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
			ref.current.SelectionBehaviorLeft = Enum.SelectionBehavior.Stop
			ref.current.SelectionBehaviorRight = Enum.SelectionBehavior.Stop
			ref.current.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
			ref.current.SelectionGroup = true
		end
	end, { state })

	local onPressedOutside = React.useCallback(function()
		setState(false)
	end, {})

	local callback = React.useCallback(
		function()
			setIsOpen(true)

			squadExternalContract.fireSquadAnalytics(EventNames.ScheduledSquadAction, {
				actionType = ScheduledSquadActionEnum.ScheduleParty,
				conversationId = props.conversationId,
				source = ScheduledSquadActionSourceEnum.ChatConversationMoreMenu,
				squadId = squadId,
				squadLocation = squadExternalContract.squadLocation,
			})
		end,
		{
			squadExternalContract.setSquadPrompt,
			props.conversationId,
			squadId,
			squadExternalContract.squadLocation,
			squadExternalContract.fireSquadAnalytics,
		}
	)

	local callback2 = React.useCallback(
		function()
			if squadId and props.conversationId ~= currentSquadParentChannelId then
				dispatch(leaveSquad(SquadPromptType.JoinAnotherSquad, squadExternalContract.setSquadPrompt, function()
					props.navigateToSquadLobby(props.conversationId)
				end, squadExternalContract.squadLocation, v))
			else
				props.navigateToSquadLobby(props.conversationId)
			end

			squadExternalContract.fireSquadAnalytics(EventNames.EnterSquadButtonPressed, {
				conversationId = props.conversationId,
				squadButtonSource = SquadButtonSourceEnum.ChatConversationMoreMenu,
				squadId = squadId,
				squadLocation = squadExternalContract.squadLocation,
				userIntention = if props.conversation and props.conversation.hasGroupUp and props.conversationId == currentSquadParentChannelId
					then SquadButtonClickIntentionEnum.View
					elseif props.conversation and props.conversation.hasGroupUp then SquadButtonClickIntentionEnum.Join
					else SquadButtonClickIntentionEnum.Create,
			})
		end,
		{
			props.navigateToSquadLobby,
			props.conversationId,
			props.conversation and props.conversation.hasGroupUp,
			squadId,
			currentSquadParentChannelId,
			squadExternalContract,
			v,
		}
	)

	local onActivated = React.useCallback(
		function(kind)
			if kind == "createJoinViewParty" then
				callback2()
			elseif kind == "scheduleParty" then
				callback()
			end

			setState(false)
		end,
		{
			callback2,
			callback,
		}
	)

	local onActivated2 = React.useCallback(function()
		telemetry.emit(ChatConversationTelemetryEvents.ConversationMoreMenuBtnClicked, {
			action = if state then ConversationActionType.CloseMoreMenu else ConversationActionType.OpenMoreMenu,
		})

		setState(not state)
	end, { state, telemetry })

	local onPressedOutside2 = React.useCallback(function()
		setIsOpen2(false)
	end, {})

	local items = React.useMemo(
		function()
			local list = {}

			table.insert(list, {
				icon = "icons/menu/groups",
				id = "createJoinViewParty",
				isDisabled = false,
				isChecked = false,
				text = if props.conversation and props.conversation.hasGroupUp and props.conversationId == currentSquadParentChannelId
					then localization.viewParty
					elseif props.conversation and props.conversation.hasGroupUp then localization.joinParty
					else localization.startParty,
			})

			table.insert(list, {
				icon = IconName.Calendar,
				id = "scheduleParty",
				isDisabled = false,
				isChecked = false,
				text = localization.scheduleAParty,
			})

			return list
		end,
		{
			props.conversation and props.conversation.hasGroupUp,
			props.conversationId,
			currentSquadParentChannelId,
		}
	)

	local ref3 = React.useRef(nil)
	return React.createElement(
		Foundation.View,
		{ tag = "auto-xy align-y-center" },
		{
			MoreMenuButton = React.createElement(Foundation.IconButton, {
				icon = {
					name = Foundation.Enums.IconName.PlusLarge,
					variant =
						if state then Foundation.Enums.IconVariant.Filled else Foundation.Enums.IconVariant.Regular,
				},
				variant =
					if state then Foundation.Enums.ButtonVariant.Standard else Foundation.Enums.ButtonVariant.Utility,
				isCircular = true,
				LayoutOrder = props.layoutOrder,
				onActivated = onActivated2,
				size = Foundation.Enums.InputSize.Medium,
				testId = "ChatConversationMoreMenuButton",
				ref = ref3,
			}),
			ScheduledSquadSheet = React.createElement(ScheduledSquadSheet, {
				conversationId = props.conversationId,
				isOpen = isOpen,
				onClose = function()
					setIsOpen(false)
				end,
			}),
			Menu = React.createElement(Menu, {
				anchorRef = ref3,
				items = items,
				isOpen = state,
				onActivated = onActivated,
				onPressedOutside = onPressedOutside,
				ref = ref2,
				side = PopoverSide.Top,
			}),
			Tooltip = React.createElement(Foundation.Popover.Root, { isOpen = isOpen2 }, {
				Anchor = React.createElement(Foundation.Popover.Anchor, { anchorRef = ref3 }),
				Content = React.createElement(Foundation.Popover.Content, {
					align = {
						position = PopoverAlign.Start,
						offset = 0,
					},
					backgroundStyle = tokens.Inverse.Surface.Surface_0,
					hasArrow = true,
					onPressedOutside = onPressedOutside2,
				}, {
					TooltipText = React.createElement(Foundation.Text, {
						Text = props.tooltipText,
						tag = "auto-xy text-wrap padding-small content-inverse-emphasis text-body-small",
					}),
				}),
			}),
		}
	)
end

return React.memo(fn)