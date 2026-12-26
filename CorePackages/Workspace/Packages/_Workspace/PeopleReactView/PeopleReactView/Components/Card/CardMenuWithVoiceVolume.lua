local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local PeopleService = require(parent.PeopleService)

local InputSize = Foundation.Enums.InputSize
local Popover = Foundation.Popover
local Radius = Foundation.Enums.Radius
local Text = Foundation.Text
local View = Foundation.View

local BaseMenu = Foundation.UNSTABLE.BaseMenu
local useTokens = Foundation.Hooks.useTokens

local FFlagVoiceChatVolumePerUserMuteVolumeSync = require(PeopleReactView.Flags.FFlagVoiceChatVolumePerUserMuteVolumeSync)

local FFlagVoiceChatVolumePerUserDisableInteractionWhenMuted = require(PeopleReactView.Flags.FFlagVoiceChatVolumePerUserDisableInteractionWhenMuted)

local fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry = PeopleService.getService("Flags").FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry
local ENTRY_POINT = PeopleService.getService("Constants").ANALYTICS.ENTRY_POINT

local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")

local function VoiceVolumeSlider(props)
	local localization = useLocalization({ volumeLabel = "CoreScripts.InGameMenu.GameSettings.Volume" })

	local PeopleAnalyticsManager
	local ref
	if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then
		PeopleAnalyticsManager = React.useMemo(function()
			return PeopleService.getService("PeopleAnalyticsManager")
		end, {})
		ref = React.useRef(nil)
	end

	local isMutedByLocalUser = FFlagVoiceChatVolumePerUserDisableInteractionWhenMuted
		and props.isMutedByLocalUser == true

	local ref2 = React.useRef(false)
	local state, setState = React.useBinding(props.getPlayerVoiceVolume(props.userId))

	React.useEffect(function()
		return props.subscribePlayerVoiceVolume(props.userId, function(p)
			if not ref2.current then
				setState(p)
			end
		end)
	end, { props.userId, props.subscribePlayerVoiceVolume })

	local onValueChanged = React.useCallback(function(p: number)
		setState(p)
		props.setPlayerVoiceVolume(props.userId, p)
	end, { props.userId, props.setPlayerVoiceVolume })

	local onDragStarted = React.useCallback(
		function()
			ref2.current = true

			if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry and PeopleAnalyticsManager and ref then
				local wasMutedAtStart
				if props.getPlayerIsLocalMuted then
					wasMutedAtStart = props.getPlayerIsLocalMuted(props.userId)
				else
					wasMutedAtStart = props.isMutedByLocalUser == true
				end
				ref.current = {
					oldVolume = props.getPlayerVoiceVolume(props.userId),
					wasMutedAtStart = wasMutedAtStart,
					startTimestampMs = DateTime.now().UnixTimestampMillis,
				}
				PeopleAnalyticsManager:trackPerUserVoiceVolumeSliderTouch(ENTRY_POINT.PEOPLE_CARD)
			end
		end,
		{
			if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then props.userId else nil,
			if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then props.getPlayerVoiceVolume else nil,
			if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then props.getPlayerIsLocalMuted else nil,

			if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then props.isMutedByLocalUser else nil,
			if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then PeopleAnalyticsManager else nil,
			if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then ref else nil,
		}
	)

	local onDragEnded = React.useCallback(
		function()
			ref2.current = false

			if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry and PeopleAnalyticsManager and ref then
				local current = ref.current
				ref.current = nil
				if current then
					local playerVoiceVolume = props.getPlayerVoiceVolume(props.userId)

					local playSessionId
					if rbxAnalyticsServiceExposePlaySessionId then
						playSessionId = RbxAnalyticsService:GetPlaySessionId()
					end

					PeopleAnalyticsManager:trackPerUserVoiceVolumeChanged({
						entryPoint = ENTRY_POINT.PEOPLE_CARD,
						targetUserId = props.userId,
						oldVolume = current.oldVolume,
						newVolume = playerVoiceVolume,
						wasMutedAtStart = current.wasMutedAtStart,
						playSessionId = playSessionId,
						voiceSessionId = if props.getVoiceSessionId then props.getVoiceSessionId() else nil,
						dragDurationMs = math.max(0, DateTime.now().UnixTimestampMillis - current.startTimestampMs),
					})
				end
			end

			if FFlagVoiceChatVolumePerUserMuteVolumeSync then
				return
			end
			setState(props.getPlayerVoiceVolume(props.userId))
		end,
		{
			props.userId,
			props.getPlayerVoiceVolume,
			if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then props.getVoiceSessionId else nil,
			if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then PeopleAnalyticsManager else nil,
			if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then ref else nil,
		}
	)

	return React.createElement(View, {
		tag = "col gap-small size-full-0 auto-y padding-x-medium padding-y-small",
		LayoutOrder = props.layoutOrder,
	}, {
		Title = React.createElement(Text, {
			Text = localization.volumeLabel,
			tag = {
				["auto-xy text-body-medium content-muted"] = isMutedByLocalUser,
				["auto-xy text-body-medium content-emphasis"] = not isMutedByLocalUser,
			},
		}),
		VolumeSlider = React.createElement(Foundation.Slider, {
			key = if FFlagVoiceChatVolumePerUserDisableInteractionWhenMuted
				then isMutedByLocalUser and "disabled" or "enabled"
				else nil,

			value = state,
			range = NumberRange.new(props.voiceVolumeMin, props.voiceVolumeMax),
			knobVisibility = Foundation.Enums.Visibility.Always,
			isContained = true,
			step = 0.1,
			width = UDim.new(1, 0),
			isDisabled = isMutedByLocalUser,
			onValueChanged = onValueChanged,
			onDragStarted = onDragStarted,
			onDragEnded = onDragEnded,
		}),
	})
end

local function CardMenuWithVoiceVolume(props)
	local tokens = useTokens()
	local standard = tokens.Stroke.Standard
	local padding = {
		left = UDim.new(0, tokens.Size.Size_250),
		right = UDim.new(0, tokens.Size.Size_250),
		top = UDim.new(0, tokens.Padding.XSmall),
		bottom = UDim.new(0, tokens.Padding.XSmall),
	}

	local children = {}

	for layoutOrder, menuGroup in props.menuGroups do
		local children2 = {}
		for layoutOrder2, item in menuGroup.items do
			local id = tostring(item.id)
			children2[id] = React.createElement(BaseMenu.Item, {
				LayoutOrder = layoutOrder2,
				id = item.id,
				text = item.text,
				icon = item.icon,
				onActivated = item.onActivated,
			})
		end

		if menuGroup.title ~= nil then
			children2.SectionTitle = React.createElement(View, {
				LayoutOrder = 0,
				tag = "row align-y-center size-full-0 auto-y",
				padding = padding,
			}, {
				Label = React.createElement(Text, {
					Text = menuGroup.title,
					tag = "fill auto-xy text-align-x-left text-truncate-end text-caption-small content-muted",
				}),
			})
		end

		if menuGroup.showVolumeSlider then
			children2.VoiceVolumeSlider = React.createElement(VoiceVolumeSlider, {
				userId = props.userId,
				voiceVolumeMin = props.voiceVolumeMin,
				voiceVolumeMax = props.voiceVolumeMax,
				getPlayerVoiceVolume = props.getPlayerVoiceVolume,
				subscribePlayerVoiceVolume = props.subscribePlayerVoiceVolume,
				setPlayerVoiceVolume = props.setPlayerVoiceVolume,
				isMutedByLocalUser = props.isMutedByLocalUser,
				getPlayerIsLocalMuted = if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry
					then props.getPlayerIsLocalMuted
					else nil,

				getVoiceSessionId = if fFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry
					then props.getVoiceSessionId
					else nil,

				layoutOrder = #menuGroup.items + 1,
			})
		end

		children[`Group_{layoutOrder}`] = React.createElement(BaseMenu.Group, {
			LayoutOrder = layoutOrder,
		}, children2)
	end

	return React.createElement(Popover.Root, {
		isOpen = props.isOpen,
		testId = "--foundation-menu",
	}, {
		Anchor = React.createElement(Popover.Anchor, nil, props.children),
		Content = React.createElement(Popover.Content, {
			side = {
				position = Foundation.Enums.PopoverSide.Bottom,
				offset = standard + tokens.Padding.Small,
			},
			align = Foundation.Enums.PopoverAlign.Start,
			hasArrow = false,
			onPressedOutside = props.onPressedOutside,
			backgroundStyle = tokens.Color.Surface.Surface_200,
			radius = Radius.Medium,
		}, {
			Menu = React.createElement(BaseMenu.Root, {
				size = InputSize.Medium,
				onNestedLeafActivated = props.onPressedOutside,
				radius = Radius.Medium,
			}, children),
		}),
	})
end

return React.memo(CardMenuWithVoiceVolume)