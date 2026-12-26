local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)
local PeopleService = require(parent.PeopleService)

local fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry = PeopleService.getService("Flags").FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry
local ENTRY_POINT = PeopleService.getService("Constants").ANALYTICS.ENTRY_POINT

local View = Foundation.View
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local ControlState = Foundation.Enums.ControlState
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useTokens = Foundation.Hooks.useTokens
local useCursor = Foundation.Hooks.useCursor
local useSignalState = SignalsReact.useSignalState

local VoiceVolumePopover = require(PeopleReactView.Components.Buttons.VoiceVolumePopover)

local signal = Signals.createSignal("")
local signal2 = Signals.createSignal(false)

local memo = React.memo(function(p)
	local tokens = useTokens()
	local name = useSignalState(p.animatedIcon or signal)
	local signalState = useSignalState(p.isGrayedOut or signal2)

	if name ~= "" then
		return (React.createElement(Foundation.Icon, {
			name = name,
			size = IconSize.Medium,
			style = {
				Transparency = if signalState then tokens.Color.Common.Shadow.Transparency else nil,
			},
		}))
	end
	return nil
end)

local function MuteVolumeButton(props)
	local tokens = useTokens()
	local xxSmall = tokens.Gap.XXSmall
	local config = props.config

	local state, setState = React.useState(false)
	local ref
	if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then
		ref = React.useRef(false)
	end
	local state2, setState2 = React.useState(ControlState.Initialize)
	local state3, setState3 = React.useState(ControlState.Initialize)

	local selectionImageObject = useCursor({
		radius = UDim.new(0, tokens.Radius.Medium),
		offset = tokens.Size.Size_150,
		borderWidth = tokens.Stroke.Thicker,
	})

	local onActivated = React.useCallback(function()
		config.onActivated(props.entryPoint)
	end, { config.onActivated, props.entryPoint })

	local onActivated2 = if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry
		then React.useCallback(function()
			if props.userId == nil or not ref then
				return
			end

			local current = not ref.current
			ref.current = current
			if current then
				PeopleService.getService("PeopleAnalyticsManager")
					:recordPerUserVoiceVolumeUiOpened(props.entryPoint or ENTRY_POINT.PEOPLE_LIST)
			end
			setState(current)
		end, { props.entryPoint, props.userId })
		else React.useCallback(function()
			setState(function(flag)
				return not flag
			end)
		end, {})

	local onClose = React.useCallback(function()
		if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry and ref then
			ref.current = false
		end
		setState(false)
	end, {})

	local ref2 = React.useCallback(function(p)
		if props.onButtonMount then
			props.onButtonMount(p, props.muteButtonName)
		end
	end, { props.onButtonMount, props.muteButtonName })

	local ref3 = React.useCallback(function(p)
		if props.onButtonMount then
			props.onButtonMount(p, props.volumeButtonName)
		end
	end, { props.onButtonMount, props.volumeButtonName })

	local onStateChanged = React.useCallback(function(p)
		setState2(p)
	end, {})

	local onStateChanged2 = React.useCallback(function(p)
		setState3(p)
	end, {})

	local isOpen = state and props.userId ~= nil

	local size_1000 = tokens.Size.Size_1000
	local size_1000_2 = tokens.Size.Size_1000
	local layoutOrder = props.LayoutOrder or config.layoutOrder

	local function getInteractionOverlayStyle(state) -- 2 equivalent calls inferred from this helper
		if state == ControlState.Pressed then
			return tokens.Color.State.Press
		elseif state == ControlState.Hover then
			return tokens.Color.State.Hover
		end
		return nil
	end

	local interactionOverlayStyle = getInteractionOverlayStyle(state2) -- inferred equivalent call
	local interactionOverlayStyle2 = getInteractionOverlayStyle(state3) -- inferred equivalent call
	local muteHalf = React.createElement(View, {
		tag = "size-1000-1000",
		onActivated = onActivated,
		onStateChanged = onStateChanged,
		selection = { SelectionImageObject = selectionImageObject },
		LayoutOrder = layoutOrder,
		ref = ref2,
		stateLayer = { affordance = StateLayerAffordance.None },
	}, {
		Background = React.createElement(
			View,
			{ tag = "radius-left-medium size-1000-1000 bg-action-standard" },
			{
				StateOverlay = if interactionOverlayStyle
					then React.createElement(View, {
						backgroundStyle = interactionOverlayStyle,
						tag = "radius-left-medium size-full",
					})
					else nil,
			}
		),

		IconOverlay = React.createElement(
			View,
			{ tag = "row align-x-center align-y-center size-full", ZIndex = 2, Active = false },
			{
				Icon = React.createElement(memo, {
					animatedIcon = config.animatedIcon,
					isGrayedOut = config.isGrayedOut,
				}),
			}
		),
	})

	local chevronHalf = React.createElement(View, {
		tag = "size-1000-1000",
		onActivated = onActivated2,
		onStateChanged = onStateChanged2,
		selection = { SelectionImageObject = selectionImageObject },
		LayoutOrder = layoutOrder + 1,
		ref = ref3,
		stateLayer = { affordance = StateLayerAffordance.None },
	}, {
		Background = React.createElement(
			View,
			{ tag = "radius-right-medium size-1000-1000 bg-action-standard" },
			{
				StateOverlay = if interactionOverlayStyle2
					then React.createElement(View, {
						backgroundStyle = interactionOverlayStyle2,
						tag = "radius-right-medium size-full",
					})
					else nil,
			}
		),

		IconOverlay = React.createElement(
			View,
			{ tag = "row align-x-center align-y-center size-full padding-right-xxsmall", ZIndex = 2, Active = false },
			{
				ChevronIcon = React.createElement(Foundation.Icon, {
					name = if isOpen then IconName.ChevronSmallUp else IconName.ChevronSmallDown,
					size = IconSize.Large,
				}),
			}
		),
	})

	return React.createElement(VoiceVolumePopover, {
		userId = props.userId,
		isOpen = isOpen,
		onClose = onClose,
		layoutOrder = layoutOrder,
		muteHalf = muteHalf,
		chevronHalf = chevronHalf,
		pillWidth = size_1000 * 2 + xxSmall,
		pillHeight = size_1000_2,
		alignOffset = size_1000 + xxSmall,
		isMutedByLocalUser = config.isGrayedOut,
		entryPoint = if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then props.entryPoint else nil,
	})
end

return MuteVolumeButton