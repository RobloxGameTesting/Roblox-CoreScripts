local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local Foundation = require(parent.Foundation)
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local Menu = Foundation.Menu
local View = Foundation.View

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local PersonButtonConfigs = require(PeopleReactView.Configs.PersonButtonConfigs)
local useGetPeopleService = require(PeopleReactView.Hooks.useGetPeopleService)

local PersonButton = require(PeopleReactView.Components.Buttons.PersonButton)
local CardMenuWithVoiceVolume = require(PeopleReactView.Components.Card.CardMenuWithVoiceVolume)
local useDismissWhenOutOfView = require(PeopleReactView.Hooks.useDismissWhenOutOfView)

local Constants = require(PeopleReactView.Constants)

local PeopleService = require(parent.PeopleService)
local Flags = PeopleService.getService("Flags")
local FFlagVoiceVolumeControlsPerUserPlayerGridMenu = Flags.FFlagVoiceVolumeControlsPerUserPlayerGridMenu
local FFlagPeoplePageDismissCardMenuOnScrollOutOfView = Flags.FFlagPeoplePageDismissCardMenuOnScrollOutOfView

local FFlagVoiceChatVolumePerUserDisableInteractionWhenMuted = require(PeopleReactView.Flags.FFlagVoiceChatVolumePerUserDisableInteractionWhenMuted)

local FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry = Flags.FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry

local function CardMenu(props)
	local localization = useLocalization({
		unblock = Constants.PEOPLEPAGE.PERSON_BUTTONS.LOCALIZED_STRINGS.UNBLOCK,
		block = Constants.PEOPLEPAGE.PERSON_BUTTONS.LOCALIZED_STRINGS.BLOCK,
		unmute = Constants.PEOPLEPAGE.PERSON_BUTTONS.LOCALIZED_STRINGS.UNMUTE,
		mute = Constants.PEOPLEPAGE.PERSON_BUTTONS.LOCALIZED_STRINGS.MUTE,
		report = Constants.PEOPLEPAGE.PERSON_BUTTONS.LOCALIZED_STRINGS.REPORT,
		voiceSectionTitle = if FFlagVoiceVolumeControlsPerUserPlayerGridMenu
			then Constants.PEOPLEPAGE.CARD_MENU.LOCALIZED_STRINGS.VOICE_SECTION_TITLE
			else nil,
	})

	local PeopleBlockStatusStore = useGetPeopleService("PeopleBlockStatusStore")
	local PeopleVoiceChatStore = useGetPeopleService("PeopleVoiceChatStore")
	local PeopleAnalyticsManager = useGetPeopleService("PeopleAnalyticsManager")
	local Constants2 = useGetPeopleService("Constants")

	local personButtonConfigs = PersonButtonConfigs(props.person.UserId)

	local signalState = SignalsReact.useSignalState(PeopleBlockStatusStore.getPlayerBlockStatus(props.person.UserId))
	local signalState2 = SignalsReact.useSignalState(PeopleVoiceChatStore.getPlayerIsLocalMuted(props.person.UserId))
	local signalState3 = SignalsReact.useSignalState(PeopleVoiceChatStore.getPlayerIsTalking(props.person.UserId))

	local signalState4 = if FFlagVoiceVolumeControlsPerUserPlayerGridMenu
		then SignalsReact.useSignalState(PeopleVoiceChatStore.getShowVolumeControl)
		else false

	local shouldShow = if FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry
		then signalState4 and personButtonConfigs[Constants2.PERSON_BUTTONS.MUTE_PLAYER].shouldShow()
		else false

	local isOpen, setIsOpen = React.useState(false)

	local callback = React.useCallback(function(flag: boolean)
		props.onIsOpenChanged(flag)
		setIsOpen(flag)
	end, { props.onIsOpenChanged })

	local onPressedOutside = React.useCallback(function()
		PeopleAnalyticsManager:trackPersonCardMenuToggled(false)
		callback(false)
	end, { callback })

	local onActivated = React.useCallback(
		function()
			local flag = not isOpen
			PeopleAnalyticsManager:trackPersonCardMenuToggled(flag)

			if FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry and flag and shouldShow then
				PeopleAnalyticsManager:recordPerUserVoiceVolumeUiOpened(
					Constants2.ANALYTICS.ENTRY_POINT.PEOPLE_CARD
				)
			end

			callback(flag)
		end,
		{
			isOpen,
			callback,
			if FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then shouldShow else nil,
			if FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then Constants2 else nil,
		}
	)

	local ref
	if FFlagPeoplePageDismissCardMenuOnScrollOutOfView then
		ref = React.useRef(nil)
		useDismissWhenOutOfView(isOpen, onPressedOutside, ref)
	end

	local animatedIcon = React.useMemo(function()
		return personButtonConfigs[Constants2.PERSON_BUTTONS.MUTE_PLAYER].animatedIcon
	end, { personButtonConfigs })

	local callback2
	if FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then
		local getPlayerIsLocalMuted = PeopleVoiceChatStore.getPlayerIsLocalMuted
		callback2 = React.useCallback(function(p: number)
			if p and getPlayerIsLocalMuted then
				return getPlayerIsLocalMuted(p)(false)
			end
			return false
		end, { getPlayerIsLocalMuted })
	end

	local v = if FFlagVoiceVolumeControlsPerUserPlayerGridMenu
		then React.useMemo(
			function()
				local personButtonConfig = personButtonConfigs[Constants2.PERSON_BUTTONS.MUTE_PLAYER]
				local personButtonConfig2 = personButtonConfigs[Constants2.PERSON_BUTTONS.BLOCK_PLAYER]
				local personButtonConfig3 = personButtonConfigs[Constants2.PERSON_BUTTONS.REPORT_PLAYER]
				local PEOPLE_CARD = Constants2.ANALYTICS.ENTRY_POINT.PEOPLE_CARD

				local list = {}
				local items = {}

				local item
				if personButtonConfig.shouldShow() then
					item = {
						id = "mute",
						text = if signalState2 then localization.unmute else localization.mute,
						icon = if signalState2 then IconName.SpeakerSlash else IconName.Speaker,
						onActivated = function()
							personButtonConfig.onActivated(PEOPLE_CARD)
						end,
					}
				end

				if item and not signalState4 then
					table.insert(items, item)
				end

				if personButtonConfig2.shouldShow() then
					table.insert(items, {
						id = "block",
						text = if signalState then localization.unblock else localization.block,
						icon = IconName.CircleSlash,
						onActivated = function()
							personButtonConfig2.onActivated(PEOPLE_CARD)
							callback(false)
						end,
					})
				end
				if personButtonConfig3.shouldShow() then
					table.insert(items, {
						id = "report",
						text = localization.report,
						icon = IconName.Flag,
						onActivated = function()
							personButtonConfig3.onActivated(PEOPLE_CARD)
						end,
					})
				end
				if #items > 0 then
					table.insert(list, { items = items })
				end

				if item and signalState4 then
					table.insert(list, {
						title = localization.voiceSectionTitle,
						showVolumeSlider = true,
						items = { item },
					})
				end

				return list
			end,
			{
				signalState,
				signalState2,
				callback,
				personButtonConfigs,
				localization,
				signalState4,
			}
		)
		else React.useMemo(function()
			local personButtonConfig = personButtonConfigs[Constants2.PERSON_BUTTONS.MUTE_PLAYER]
			local personButtonConfig2 = personButtonConfigs[Constants2.PERSON_BUTTONS.BLOCK_PLAYER]
			local personButtonConfig3 = personButtonConfigs[Constants2.PERSON_BUTTONS.REPORT_PLAYER]

			local list = {}

			if personButtonConfig.shouldShow() then
				table.insert(list, {
					id = "mute",
					text = if signalState2 then localization.unmute else localization.mute,
					icon = if signalState2 then IconName.SpeakerSlash else IconName.Speaker,
					onActivated = function()
						personButtonConfig.onActivated(Constants2.ANALYTICS.ENTRY_POINT.PEOPLE_CARD)
					end,
				})
			end
			if personButtonConfig2.shouldShow() then
				table.insert(list, {
					id = "block",
					text = if signalState then localization.unblock else localization.block,
					icon = IconName.CircleSlash,
					onActivated = function()
						personButtonConfig2.onActivated(Constants2.ANALYTICS.ENTRY_POINT.PEOPLE_CARD)
						callback(false)
					end,
				})
			end
			if personButtonConfig3.shouldShow() then
				table.insert(list, {
					id = "report",
					text = localization.report,
					icon = IconName.Flag,
					onActivated = function()
						personButtonConfig3.onActivated(Constants2.ANALYTICS.ENTRY_POINT.PEOPLE_CARD)
					end,
				})
			end

			return list
		end, { signalState, signalState2, callback, personButtonConfigs, localization })

	local button = React.createElement(PersonButton, {
		icon = {
			on = if signalState3 then nil else IconName.ThreeDotsHorizontal,
		},
		animatedIcon = if signalState3 then animatedIcon else nil,
		onActivated = onActivated,
		isBuilderIcon = not signalState3,
		isBackgroundTransparent = true,
		LayoutOrder = 1,
	})

	local menuAnchor
	if FFlagPeoplePageDismissCardMenuOnScrollOutOfView then
		menuAnchor = React.createElement(View, {
			ref = ref,
			LayoutOrder = 1,
			tag = "auto-xy",
		}, { Button = button })
	end

	if next(v) == nil then
		return nil
	end

	if FFlagVoiceVolumeControlsPerUserPlayerGridMenu then
		return React.createElement(
			CardMenuWithVoiceVolume,
			{
				isOpen = isOpen,
				menuGroups = v,
				onPressedOutside = onPressedOutside,
				userId = props.person.UserId,
				voiceVolumeMin = Constants2.VOICE_CHAT.VOICE_VOLUME.MIN,
				voiceVolumeMax = Constants2.VOICE_CHAT.VOICE_VOLUME.MAX,
				getPlayerVoiceVolume = PeopleVoiceChatStore.getPlayerVoiceVolume,
				subscribePlayerVoiceVolume = PeopleVoiceChatStore.subscribePlayerVoiceVolume,
				setPlayerVoiceVolume = PeopleVoiceChatStore.setPlayerVoiceVolume,
				isMutedByLocalUser =
					if FFlagVoiceChatVolumePerUserDisableInteractionWhenMuted then signalState2 else nil,
				getPlayerIsLocalMuted =
					if FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry then callback2 else nil,

				getVoiceSessionId = if FFlagVoiceVolumeControlsEnablePerUserVolumeInteractionTelemetry
					then PeopleVoiceChatStore.getVoiceSessionId
					else nil,
			},
			{
				MenuAnchor = menuAnchor or button,
			}
		)
	end

	return React.createElement(Menu, {
		isOpen = isOpen,
		items = v,
		size = InputSize.Medium,
		onPressedOutside = onPressedOutside,
	}, {
		MenuAnchor = menuAnchor or button,
	})
end

return React.memo(CardMenu)