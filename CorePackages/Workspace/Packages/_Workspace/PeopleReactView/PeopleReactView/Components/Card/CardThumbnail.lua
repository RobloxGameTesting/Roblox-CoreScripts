local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local Input = Responsive.Input

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local useLastInputMode = FocusNavigationUtils.useLastInputMode

local Foundation = require(parent.Foundation)
local getRbxThumb = Foundation.Utility.getRbxThumb
local ControlState = Foundation.Enums.ControlState
local InputSize = Foundation.Enums.InputSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local ThumbnailType = Foundation.Enums.ThumbnailType
local ThumbnailSize = Foundation.Enums.ThumbnailSize
local Image = Foundation.Image
local View = Foundation.View

local PersonButtonConfigs = require(PeopleReactView.Configs.PersonButtonConfigs)
local useGetPeopleService = require(PeopleReactView.Hooks.useGetPeopleService)
local useIsComponentInputEnded = require(PeopleReactView.Hooks.useIsComponentInputEnded)

local CardMenu = require(PeopleReactView.Components.Card.CardMenu)
local ConnectButton = require(PeopleReactView.Components.Card.ConnectButton)

local FFlagSideSheetOpenPeoplePage = require(parent.SharedFlags).FFlagSideSheetOpenPeoplePage
local FFlagPeoplePageAvatarBackground = require(PeopleReactView.Flags.FFlagPeoplePageAvatarBackground)

local useAvatarBackgroundImage =
	if FFlagPeoplePageAvatarBackground then require(PeopleReactView.Hooks.useAvatarBackgroundImage) else nil

local defineFastFlag = game:DefineFastFlag("PeoplePageFixCardMenuZIndex", false)

local function CardThumbnail(props)
	local ref = React.useRef(nil)

	local preferredInput = usePreferredInput()
	local lastInputMode = useLastInputMode()

	local Constants = useGetPeopleService("Constants")
	local PeopleVoiceChatStore = useGetPeopleService("PeopleVoiceChatStore")

	local personButtonConfigs = PersonButtonConfigs(props.person.UserId)

	local image
	if FFlagPeoplePageAvatarBackground then
		image = useAvatarBackgroundImage(props.person.UserId)
	end

	local personButtonConfig = React.useMemo(function()
		return personButtonConfigs[Constants.PERSON_BUTTONS.INSPECT]
	end, { personButtonConfigs })

	local signalState = SignalsReact.useSignalState(PeopleVoiceChatStore.getPlayerIsTalking(props.person.UserId))

	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)
	local state3, setState3
	if FFlagSideSheetOpenPeoplePage then
		state3, setState3 = React.useState(false)
	end
	local state4, onIsOpenChanged = React.useState(false)
	local isComponentInputEnded = useIsComponentInputEnded(ref)

	local onStateChanged = React.useCallback(function(p)
		setState(p == ControlState.Hover)
	end, {})

	local onStateChanged2 = React.useCallback(function(p)
		setState2(p == ControlState.Hover)
	end, {})

	local onStateChanged3 = if FFlagSideSheetOpenPeoplePage
		then React.useCallback(function(p)
			setState3(p == ControlState.Hover or p == ControlState.Pressed)
		end, {})
		else nil

	local visible = React.useMemo(function()
		return state or state4 or signalState or lastInputMode == "Focus" or preferredInput ~= Input.Pointer
	end, { state, state4, signalState, preferredInput, lastInputMode })

	local result = React.useMemo(
		function()
			if FFlagSideSheetOpenPeoplePage then
				return state2 or state3 or state4 or isComponentInputEnded
			end
			return state2 or state4 or isComponentInputEnded
		end,
		if FFlagSideSheetOpenPeoplePage then { state2, state3, state4, isComponentInputEnded } else {
			state2,
			state4,
			isComponentInputEnded,
		}
	)

	local callback = React.useCallback(function()
		personButtonConfig.onActivated(Constants.ANALYTICS.ENTRY_POINT.PEOPLE_CARD)
	end, { personButtonConfig.onActivated })

	return React.createElement(View, {
		tag = "size-full aspect-1-1 radius-medium",
		selection = {
			Selectable = personButtonConfig.shouldShow(),
		},
		LayoutOrder = props.layoutOrder,
		stateLayer = {
			affordance = if result then StateLayerAffordance.None else StateLayerAffordance.Background,
		},
		onActivated = if personButtonConfig.shouldShow() then callback else nil,
		onStateChanged = onStateChanged,
		ref = ref,
	}, {
		AvatarBackground = if image
			then React.createElement(Image, {
				tag = "size-full radius-top-medium",
				Image = image,
				ScaleType = Enum.ScaleType.Crop,
				ZIndex = 0,
				testId = "person-card-avatar-background",
			})
			else nil,

		AvatarThumbnailContainer = React.createElement(
			View,
			{ tag = "size-full padding-medium" },
			{
				AvatarThumbnail = React.createElement(Image, {
					tag = "size-full",
					Image = getRbxThumb(ThumbnailType.Avatar, props.person.UserId, ThumbnailSize.Medium),
				}),
			}
		),
		ThumbnailHeaderBar = React.createElement(View, {
			tag = "row size-full-0 auto-y align-x-right padding-small",
			ZIndex = if defineFastFlag then 2 else nil,
		}, {
			CardMenuBackground = React.createElement(View, {
				AutomaticSize = Enum.AutomaticSize.XY,
				selection = { Selectable = false },
				stateLayer = { affordance = StateLayerAffordance.None },
				onStateChanged = onStateChanged2,
				Visible = visible,
			}, {
				CardMenu = React.createElement(CardMenu, {
					person = props.person,
					onIsOpenChanged = onIsOpenChanged,
				}),
			}),
		}),
		ConnectButtonAnchor = if FFlagSideSheetOpenPeoplePage and props.isCompactCardLayout
			then React.createElement(
				View,
				{ tag = "position-bottom-left anchor-bottom-left auto-xy padding-small", ZIndex = 2 },
				{
					ConnectButtonBackground = React.createElement(ConnectButton, {
						person = props.person,
						size = InputSize.Small,
						onStateChanged = onStateChanged3,
					}),
				}
			)
			else nil,
	})
end

return React.memo(CardThumbnail)