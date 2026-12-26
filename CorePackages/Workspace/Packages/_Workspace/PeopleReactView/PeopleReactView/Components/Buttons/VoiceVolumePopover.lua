local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local PeopleService = require(parent.PeopleService)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local View = Foundation.View
local Text = Foundation.Text
local Popover = Foundation.Popover
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign
local Radius = Foundation.Enums.Radius
local useScaledValue = Foundation.Hooks.useScaledValue
local useTokens = Foundation.Hooks.useTokens
local useSignalState = SignalsReact.useSignalState

local FFlagVoiceChatVolumePerUserDisableInteractionWhenMuted = require(PeopleReactView.Flags.FFlagVoiceChatVolumePerUserDisableInteractionWhenMuted)
local FFlagVoiceChatVolumePerUserMuteVolumeSync = require(PeopleReactView.Flags.FFlagVoiceChatVolumePerUserMuteVolumeSync)

local fFlagPeoplePageDismissVolumePopoverOnScrollOutOfView = PeopleService.getService("Flags").FFlagPeoplePageDismissVolumePopoverOnScrollOutOfView
local useDismissWhenOutOfView = require(PeopleReactView.Hooks.useDismissWhenOutOfView)

local fFlagPeoplePageFlipVolumePopoverToFitViewport = PeopleService.getService("Flags").FFlagPeoplePageFlipVolumePopoverToFitViewport

local usePopoverSideToFitScrollingViewport = require(PeopleReactView.Hooks.usePopoverSideToFitScrollingViewport)

local fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry = PeopleService.getService("Flags").FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry

local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")

local VOICE_VOLUME = PeopleService.getService("Constants").VOICE_CHAT.VOICE_VOLUME
local ENTRY_POINT = PeopleService.getService("Constants").ANALYTICS.ENTRY_POINT
local signal = Signals.createSignal(false)

local function VoiceVolumePopover(props)
	local tokens = useTokens()
	local localization = useLocalization({ voiceChatVolume = "CoreScripts.InGameMenu.VoiceChatVolumeLower" })

	local PeopleVoiceChatStore = React.useMemo(function()
		return PeopleService.getService("PeopleVoiceChatStore")
	end, {})

	local PeopleAnalyticsManager
	local entryPoint
	local callback
	local ref
	if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then
		PeopleAnalyticsManager = React.useMemo(function()
			return PeopleService.getService("PeopleAnalyticsManager")
		end, {})
		entryPoint = props.entryPoint or ENTRY_POINT.PEOPLE_LIST
		local getPlayerIsLocalMuted = PeopleVoiceChatStore.getPlayerIsLocalMuted
		callback = React.useCallback(function()
			if props.userId and getPlayerIsLocalMuted then
				return getPlayerIsLocalMuted(props.userId)(false)
			end
			return false
		end, { props.userId, getPlayerIsLocalMuted })
		ref = React.useRef(nil)
	end

	local signalState = false
	if FFlagVoiceChatVolumePerUserDisableInteractionWhenMuted then
		signalState = useSignalState(props.isMutedByLocalUser or signal)
	end

	local v = FFlagVoiceChatVolumePerUserDisableInteractionWhenMuted and signalState

	local scaledValue = useScaledValue(260)

	local size_2800 = if fFlagPeoplePageFlipVolumePopoverToFitViewport then tokens.Size.Size_2800 else nil

	local ref2 = React.useRef(false)

	local callback2 = React.useCallback(function()
		if props.userId and PeopleVoiceChatStore.getPlayerVoiceVolume then
			return PeopleVoiceChatStore.getPlayerVoiceVolume(props.userId)
		end
		return VOICE_VOLUME.DEFAULT
	end, { props.userId, PeopleVoiceChatStore })

	local state, setState = React.useBinding(callback2())

	React.useEffect(function()
		if not props.isOpen or not props.userId then
			ref2.current = false
			if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry and ref then
				ref.current = nil
			end
			return
		end

		setState(callback2())
		if PeopleVoiceChatStore.subscribePlayerVoiceVolume then
			return PeopleVoiceChatStore.subscribePlayerVoiceVolume(props.userId, function(p)
				if not ref2.current then
					setState(p)
				end
			end)
		end
	end, { props.isOpen, props.userId, callback2, PeopleVoiceChatStore })

	local onValueChanged = React.useCallback(function(p: number)
		setState(p)
		if props.userId and PeopleVoiceChatStore.setPlayerVoiceVolume then
			PeopleVoiceChatStore.setPlayerVoiceVolume(props.userId, p)
		end
	end, { props.userId, PeopleVoiceChatStore })

	local onDragStarted = if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry
		then React.useCallback(function()
			ref2.current = true
			if PeopleAnalyticsManager and ref and callback and entryPoint then
				ref.current = {
					oldVolume = callback2(),
					wasMutedAtStart = callback(),
					startTimestampMs = DateTime.now().UnixTimestampMillis,
				}
				PeopleAnalyticsManager:trackPerUserVoiceVolumeSliderTouch(entryPoint)
			end
		end, { callback2, callback, PeopleAnalyticsManager, entryPoint, ref })
		else React.useCallback(function()
			ref2.current = true
		end, {})

	local onDragEnded = if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry
		then React.useCallback(
			function()
				ref2.current = false

				if PeopleAnalyticsManager and props.userId and ref and entryPoint then
					local current = ref.current
					ref.current = nil
					if current then
						local newVolume = callback2()

						local playSessionId
						if rbxAnalyticsServiceExposePlaySessionId then
							playSessionId = RbxAnalyticsService:GetPlaySessionId()
						end

						PeopleAnalyticsManager:trackPerUserVoiceVolumeChanged({
							entryPoint = entryPoint,
							targetUserId = props.userId,
							oldVolume = current.oldVolume,
							newVolume = newVolume,
							wasMutedAtStart = current.wasMutedAtStart,
							playSessionId = playSessionId,
							voiceSessionId = if PeopleVoiceChatStore.getVoiceSessionId
								then PeopleVoiceChatStore.getVoiceSessionId()
								else nil,

							dragDurationMs = math.max(
								0,
								DateTime.now().UnixTimestampMillis - current.startTimestampMs
							),
						})
					end
				end

				if FFlagVoiceChatVolumePerUserMuteVolumeSync then
					return
				end
				setState(callback2())
			end,
			{
				callback2,
				PeopleAnalyticsManager,
				props.userId,
				entryPoint,
				ref,
				PeopleVoiceChatStore,
			}
		)
		else React.useCallback(function()
			ref2.current = false
			if FFlagVoiceChatVolumePerUserMuteVolumeSync then
				return
			end
			setState(callback2())
		end, { callback2 })

	local onPressedOutside = React.useCallback(function()
		if props.onClose then
			props.onClose()
		end
	end, { props.onClose })

	local ref3
	if fFlagPeoplePageDismissVolumePopoverOnScrollOutOfView or fFlagPeoplePageFlipVolumePopoverToFitViewport then
		ref3 = React.useRef(nil)
	end

	if fFlagPeoplePageDismissVolumePopoverOnScrollOutOfView then
		useDismissWhenOutOfView(props.isOpen, onPressedOutside, ref3)
	end

	local callback3
	local popoverSideToFitScrollingViewport

	if fFlagPeoplePageFlipVolumePopoverToFitViewport then
		local ref4 = React.useRef(nil)
		local state2, setState2 = React.useState(0)

		callback3 = React.useCallback(function(instance)
			local ref = ref4
			if ref.current then
				ref.current:Disconnect()
				ref.current = nil
			end

			local setState = setState2
			if instance == nil then
				setState(0)
				return
			end

			setState(instance.AbsoluteSize.Y)
			ref.current = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				setState(instance.AbsoluteSize.Y)
			end)
		end, {})

		React.useEffect(function()
			return function()
				local ref = ref4
				if ref.current then
					ref.current:Disconnect()
					ref.current = nil
				end
			end
		end, {})

		local max = math.max(size_2800, state2)
		popoverSideToFitScrollingViewport = usePopoverSideToFitScrollingViewport(
			props.isOpen,
			PopoverSide.Top,
			ref3,
			max,
			tokens.Stroke.Standard + tokens.Padding.Small
		)
	end

	return React.createElement(Popover.Root, { isOpen = props.isOpen }, {
		Anchor = React.createElement(Popover.Anchor, nil, {
			Pill = React.createElement(
				View,
				{
					tag = "row gap-xxsmall",
					Size = UDim2.fromOffset(props.pillWidth, props.pillHeight),
					LayoutOrder = props.layoutOrder,
					ref = if fFlagPeoplePageDismissVolumePopoverOnScrollOutOfView or fFlagPeoplePageFlipVolumePopoverToFitViewport
						then ref3
						else nil,
				},
				{
					MuteHalf = props.muteHalf,
					ChevronHalf = props.chevronHalf,
				}
			),
		}),

		Content = React.createElement(Popover.Content, {
			side = {
				position = if fFlagPeoplePageFlipVolumePopoverToFitViewport
					then popoverSideToFitScrollingViewport
					else PopoverSide.Top,
				offset = tokens.Stroke.Standard + tokens.Padding.Small,
			},
			align = { position = PopoverAlign.Start, offset = props.alignOffset or 0 },
			hasArrow = false,
			onPressedOutside = onPressedOutside,
			backgroundStyle = {
				Color3 = tokens.Color.Surface.Surface_100.Color3,
				Transparency = 1,
			},
			radius = Radius.Medium,
		}, {
			Container = React.createElement(View, {
				tag = "col gap-medium auto-y padding-large stroke-standard stroke-default radius-medium bg-surface-100",
				Size = UDim2.new(0, scaledValue, 0, 0),
				ref = if fFlagPeoplePageFlipVolumePopoverToFitViewport then callback3 else nil,
			}, {
				Content = React.createElement(
					View,
					{ tag = "col gap-medium size-full-0 auto-y padding-x-medium padding-y-small" },
					{
						Title = React.createElement(Text, {
							Text = localization.voiceChatVolume,
							tag = {
								["auto-xy text-body-medium content-muted"] = v,
								["auto-xy text-body-medium content-emphasis"] = not v,
							},
						}),
						VolumeSlider = React.createElement(Foundation.Slider, {
							key = if FFlagVoiceChatVolumePerUserDisableInteractionWhenMuted
								then v and "disabled" or "enabled"
								else nil,

							value = state,
							range = NumberRange.new(VOICE_VOLUME.MIN, VOICE_VOLUME.MAX),
							knobVisibility = Foundation.Enums.Visibility.Always,
							isContained = true,
							step = 0.1,
							isDisabled = v,
							onValueChanged = onValueChanged,
							onDragStarted = onDragStarted,
							onDragEnded = onDragEnded,
						}),
					}
				),
			}),
		}),
	})
end

return VoiceVolumePopover