local Squads = script:FindFirstAncestor("Squads")

local parent = Squads.Parent
local CrossExperienceVoice = require(parent.CrossExperienceVoice)
local UIBlox = require(parent.UIBlox)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local dependencies = require(Squads.dependencies)

local Foundation = dependencies.Foundation
local React = dependencies.React
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings
local partyVoiceVolume = game:GetEngineFeature("PartyVoiceVolume")
local Cryo = require(parent.Cryo)

local Flags = Squads.Flags
local SharedFlags = require(parent.SharedFlags)

local ContextualSlider = UIBlox.App.Slider.ContextualSlider
local CrossExperienceVoiceManager = CrossExperienceVoice.CrossExperienceVoiceManager
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local useEnableAudioFocusToggle = CrossExperienceVoice.Hooks.useEnableAudioFocusToggle
local useIsVoiceFocused = CrossExperienceVoice.Hooks.useIsVoiceFocused
local useTokens = Foundation.Hooks.useTokens
local useLocalization = dependencies.Hooks.useLocalization

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local useCurrentSquadParentChannelId = require(parent.SquadsCore.Hooks).useCurrentSquadParentChannelId

local FFlagSquadVoiceMenuFoundationRefactor = require(Flags.FFlagSquadVoiceMenuFoundationRefactor)
local FFlagSquadsEnableFoundationTestIds = require(Flags.FFlagSquadsEnableFoundationTestIds)
local FFlagEnablePartyVoiceChangersInLua = SharedFlags.FFlagEnablePartyVoiceChangersInLua
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId
local presenceType = require(parent.DataHydration).Presence.PresenceEnums.PresenceType

local component_assetscircle_24_stroke_1 = Images["component_assets/circle_24_stroke_1"]
local component_assetscircle_16 = Images["component_assets/circle_16"]

local v = {
	forceEnableAudioFocusToggle = false,
	forceShowVoiceChangerSection = false,
	openSquadVoiceChangers = function() end,
}

local function fn(props)
	local tokens = useTokens()

	local createElement = React.createElement
	local view = Foundation.View

	local props2
	if FFlagSquadVoiceMenuFoundationRefactor then
		props2 = {
			tag = "size-full-0 auto-y padding-y-small col gap-small",
			LayoutOrder = props.LayoutOrder,
			testId = props.testId,
		}
	else
		props2 = {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			padding = {
				top = UDim.new(0, tokens.Padding.Small),
				bottom = UDim.new(0, tokens.Padding.Small),
			},
			layout = {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, tokens.Gap.Small),
			},
			LayoutOrder = props.LayoutOrder,
			testId = props.testId,
		}
	end

	local reactCreateElement = React.createElement
	local text = Foundation.Text
	local props3

	if FFlagSquadVoiceMenuFoundationRefactor then
		props3 = {
			tag = "auto-xy text-truncate-end text-no-wrap text-align-x-left text-label-medium content-emphasis",
			LayoutOrder = 1,
			Text = props.labelText,
			testId = if FFlagSquadsEnableFoundationTestIds then `{props.testId}--label` else nil,
		}
	else
		props3 = {
			AutomaticSize = Enum.AutomaticSize.XY,
			fontStyle = tokens.Typography.LabelMedium,
			textStyle = tokens.Color.Content.Emphasis,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextWrapped = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 1,
			Text = props.labelText,
			testId = if FFlagSquadsEnableFoundationTestIds then `{props.testId}--label` else nil,
		}
	end

	local children = {
		Label = reactCreateElement(text, props3),

		SliderWrapper = React.createElement(
			Foundation.View,
			if FFlagSquadVoiceMenuFoundationRefactor then {
				tag = "size-full-0 auto-y",
				LayoutOrder = 2,
			} else {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 2,
			},
			{
				Slider = React.createElement(ContextualSlider, {
					width = UDim.new(1, 0),
					stepInterval = 0.1,
					min = 0,
					max = 1,
					value = props.sliderValue,
					onValueChanged = props.onValueChanged,
				}),
			}
		),
	}
	return createElement(view, props2, children)
end

local function fn2(props)
	local tokens = useTokens()

	local color3 = tokens.Color.Content.Emphasis.Color3
	local transparency = tokens.Color.Content.Emphasis.Transparency

	local createElement = React.createElement
	local view = Foundation.View

	local props2
	if FFlagSquadVoiceMenuFoundationRefactor then
		props2 = {
			tag = "size-full-0 auto-y padding-x-large padding-y-xsmall row align-x-left align-y-center gap-large",
			LayoutOrder = props.LayoutOrder,
			onActivated = props.onActivated,
			testId = props.testId,
		}
	else
		props2 = {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			padding = Vector2.new(tokens.Padding.Large, tokens.Padding.XSmall),
			layout = {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, tokens.Gap.Large),
			},
			LayoutOrder = props.LayoutOrder,
			onActivated = props.onActivated,
			testId = props.testId,
		}
	end

	local icon = React.createElement(ImageSetLabel, {
		Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 1,
		Image = props.icon,
		ImageColor3 = color3,
		ImageTransparency = transparency,
		LayoutOrder = 1,
	})

	local reactCreateElement = React.createElement
	local text = Foundation.Text
	local props3

	if FFlagSquadVoiceMenuFoundationRefactor then
		props3 = {
			tag = "auto-xy fill text-truncate-end text-no-wrap text-align-x-left text-label-medium content-emphasis",
			LayoutOrder = 2,
			Text = props.labelText,
			testId = if FFlagSquadsEnableFoundationTestIds then `{props.testId}--label` else nil,
		}
	else
		props3 = {
			AutomaticSize = Enum.AutomaticSize.XY,
			flexItem = { FlexMode = Enum.UIFlexMode.Fill },
			fontStyle = tokens.Typography.LabelMedium,
			textStyle = tokens.Color.Content.Emphasis,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextWrapped = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
			Text = props.labelText,
			testId = if FFlagSquadsEnableFoundationTestIds then `{props.testId}--label` else nil,
		}
	end

	local children = {
		Icon = icon,
		Label = reactCreateElement(text, props3),

		RadioButtonContainer = React.createElement(
			Foundation.View,
			if FFlagSquadVoiceMenuFoundationRefactor then {
				tag = "auto-x row align-x-right align-y-center",
				Size = UDim2.new(0, 0, 0, 40),
				LayoutOrder = 3,
			} else {
				Size = UDim2.new(0, 0, 0, 40),
				AutomaticSize = Enum.AutomaticSize.X,
				layout = {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				},
				LayoutOrder = 3,
			},
			{
				DefaultIcon = React.createElement(ImageSetLabel, {
					BackgroundTransparency = 1,
					Image = component_assetscircle_24_stroke_1,
					Size = UDim2.new(0, 24, 0, 24),
					ImageColor3 = color3,
					ImageTransparency = transparency,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
				}, {
					SelectedIcon = props.isSelected and React.createElement(ImageSetLabel, {
						BackgroundTransparency = 1,
						Image = component_assetscircle_16,
						Size = UDim2.new(0, 16, 0, 16),
						ImageColor3 = color3,
						ImageTransparency = transparency,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, 0),
					}),
				}),
			}
		),
	}
	return createElement(view, props2, children)
end

local function SquadLobbyVoiceChatMenu(p)
	local joined = Cryo.Dictionary.join(v, p)
	local tokens = useTokens()
	local localUserId = useLocalUserId()
	local isSelected = useIsVoiceFocused()
	local enableAudioFocusToggle = useEnableAudioFocusToggle()
	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local getPresenceByUserId = useGetPresenceByUserId(tostring(localUserId))

	local result = React.useMemo(function()
		return getPresenceByUserId and getPresenceByUserId.userPresenceType == presenceType.InGame
	end, { getPresenceByUserId })

	local lastLocation = React.useMemo(function()
		return if getPresenceByUserId and result then getPresenceByUserId.lastLocation else nil
	end, { getPresenceByUserId, result })

	local currentSquadParentChannelId = useCurrentSquadParentChannelId()

	local labelText = squadExternalContract.useParentChannelTitleSelector(currentSquadParentChannelId or "")

	local callback = React.useCallback(function()
		CrossExperienceVoiceManager.default:toggleAudioFocus()
	end, {})

	local v2 = result or not partyVoiceVolume
	local v3 = partyVoiceVolume and v2
	local v4 = result and (enableAudioFocusToggle or joined.forceEnableAudioFocusToggle)

	local sliderValue, setSliderValue = React.useState(if partyVoiceVolume then gameSettings.PartyVoiceVolume else 0)
	local sliderValue2, setSliderValue2 = React.useState(gameSettings.MasterVolume)

	local localization = useLocalization({
		volumeLabelText = "Feature.Squads.Label.Volume",
		partyVolumeLabelText = "Feature.Squads.Label.PartyVolume",
		experienceLabelText = "Feature.Squads.Label.Experience",
		voiceChatsLabelText = "Feature.Squads.Label.VoiceChats",
		partyLabelText = "Feature.Squads.Label.Party",
	})

	local labelText2 = if v3 then localization.partyLabelText else localization.partyVolumeLabelText

	local labelText3
	if partyVoiceVolume then
		labelText3 = localization.experienceLabelText
	else
		labelText3 = localization.volumeLabelText
	end

	local onActivated = React.useCallback(function()
		if not isSelected then
			callback()
		end
	end, { isSelected, callback })

	local onActivated2 = React.useCallback(function()
		if isSelected then
			callback()
		end
	end, { isSelected, callback })

	local onActivated3 = React.useCallback(function()
		if joined.openSquadVoiceChangers then
			joined.openSquadVoiceChangers()
		end
	end, { joined.openSquadVoiceChangers })

	local createElement = React.createElement
	local view = Foundation.View
	local props

	if FFlagSquadVoiceMenuFoundationRefactor then
		props = {
			tag = "size-full-0 auto-y padding-y-small radius-medium bg-surface-300 col",
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-chat-menu" or nil,
		}
	else
		props = {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			padding = Vector2.new(0, tokens.Padding.Small),
			cornerRadius = UDim.new(0, tokens.Radius.Medium),
			backgroundStyle = tokens.Color.Surface.Surface_300,
			layout = {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			},
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-chat-menu" or nil,
		}
	end
	local reactCreateElement = React.createElement
	local foundationView = Foundation.View

	local props2
	if FFlagSquadVoiceMenuFoundationRefactor then
		props2 = { tag = "size-full-0 auto-y padding-x-large col", LayoutOrder = 1 }
	else
		props2 = {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			padding = Vector2.new(tokens.Padding.Large, 0),
			layout = {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			},
			LayoutOrder = 1,
		}
	end

	local volumeLabel = v3
	if volumeLabel then
		local createElement2 = React.createElement
		local text = Foundation.Text
		local props3

		if FFlagSquadVoiceMenuFoundationRefactor then
			props3 = {
				tag = "auto-xy text-truncate-end text-no-wrap text-align-x-left padding-y-xsmall text-title-small content-muted",
				LayoutOrder = 1,
				Text = localization.volumeLabelText,
				testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-chat-menu--volume-label" or nil,
			}
		else
			props3 = {
				AutomaticSize = Enum.AutomaticSize.XY,
				fontStyle = tokens.Typography.TitleSmall,
				textStyle = tokens.Color.Content.Muted,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextWrapped = false,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 1,
				padding = Vector2.new(0, tokens.Padding.XSmall),
				Text = localization.volumeLabelText,
				testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-chat-menu--volume-label" or nil,
			}
		end

		volumeLabel = createElement2(text, props3)
	end

	local children = {
		VolumeLabel = volumeLabel,
		PartySliderGroup = partyVoiceVolume and React.createElement(fn, {
			LayoutOrder = 2,
			labelText = labelText2,
			sliderValue = sliderValue,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-chat-menu--party-volume" or nil,
			onValueChanged = function(partyVoiceVolume: number)
				gameSettings.PartyVoiceVolume = partyVoiceVolume
				setSliderValue(partyVoiceVolume)
			end,
		}),
		ExperienceSliderGroup = v2 and React.createElement(fn, {
			LayoutOrder = 3,
			labelText = labelText3,
			sliderValue = sliderValue2,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-chat-menu--experience-volume" or nil,
			onValueChanged = function(masterVolume: number)
				gameSettings.MasterVolume = masterVolume
				setSliderValue2(masterVolume)
			end,
		}),
	}
	local volumeSection = reactCreateElement(foundationView, props2, children)

	local divider = v4 and React.createElement(
		Foundation.View,
		if FFlagSquadVoiceMenuFoundationRefactor then {
			tag = "size-full-0 auto-y padding-y-small",
			LayoutOrder = 2,
		} else {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			padding = Vector2.new(0, tokens.Padding.Small),
		},
		{
			Divider = React.createElement(Foundation.View, {
				Size = UDim2.new(1, 0, 0, 1),
				backgroundStyle = tokens.Color.Stroke.Default,
			}),
		}
	)
	local voiceChatSection = v4
	if voiceChatSection then
		local createElement2 = React.createElement
		local view2 = Foundation.View

		local props3
		if FFlagSquadVoiceMenuFoundationRefactor then
			props3 = { tag = "size-full-0 auto-y col", LayoutOrder = 3 }
		else
			props3 = {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				layout = {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
				},
				LayoutOrder = 3,
			}
		end

		local createElement3 = React.createElement
		local text = Foundation.Text
		local props4

		if FFlagSquadVoiceMenuFoundationRefactor then
			props4 = {
				tag = "auto-xy text-truncate-end text-no-wrap text-align-x-left padding-x-large padding-y-xsmall text-title-small content-muted",
				LayoutOrder = 1,
				Text = localization.voiceChatsLabelText,
				testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-chat-menu--voice-chats-label"
					or nil,
			}
		else
			props4 = {
				AutomaticSize = Enum.AutomaticSize.XY,
				fontStyle = tokens.Typography.TitleSmall,
				textStyle = tokens.Color.Content.Muted,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextWrapped = false,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 1,
				padding = Vector2.new(tokens.Padding.Large, tokens.Padding.XSmall),
				Text = localization.voiceChatsLabelText,
				testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-chat-menu--voice-chats-label"
					or nil,
			}
		end

		local children2 = {
			VoiceChatLabel = createElement3(text, props4),

			PartySelector = React.createElement(fn2, {
				icon = Images["icons/menu/platformChatOff"],
				LayoutOrder = 2,
				labelText = labelText or "",
				isSelected = isSelected,
				onActivated = onActivated,
				testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-chat-menu--party-voice-selector"
					or nil,
			}),

			ExperienceSelector = React.createElement(fn2, {
				icon = Images["icons/menu/publicChatOff"],
				LayoutOrder = 3,
				labelText = lastLocation or "",
				isSelected = not isSelected,
				onActivated = onActivated2,
				testId = FFlagSquadsEnableFoundationTestIds
					and "--social-squad-voice-chat-menu--experience-voice-selector"
					or nil,
			}),
		}
		voiceChatSection = createElement2(view2, props3, children2)
	end

	local children2 = {
		VolumeSection = volumeSection,
		Divider = divider,
		VoiceChatSection = voiceChatSection,
		VoiceChangerSection = if FFlagEnablePartyVoiceChangersInLua or joined.forceShowVoiceChangerSection
			then React.createElement(
				Foundation.View,
				{ tag = "size-full-0 auto-y col", LayoutOrder = 4 },
				{
					VoiceChangerSectionLabel = React.createElement(Foundation.Text, {
						tag = "auto-xy text-truncate-end text-no-wrap text-align-x-left padding-x-large padding-y-xsmall text-title-small content-muted",
						LayoutOrder = 1,
						Text = "Voice changers",
						testId = FFlagSquadsEnableFoundationTestIds
							and "--social-squad-voice-chat-menu--voice-changers-label"
							or nil,
					}),
					OpenVoiceChangerModal = React.createElement(
						Foundation.View,
						{
							tag = "size-full-0 auto-y row align-x-left align-y-center gap-large padding-x-large padding-y-xsmall",
							LayoutOrder = 2,
							onActivated = onActivated3,
							testId = FFlagSquadsEnableFoundationTestIds
								and "--social-squad-voice-chat-menu--choose-voice-pack-button"
								or nil,
						},
						{
							ChooseVoicePackLabel = React.createElement(Foundation.Text, {
								tag = "auto-xy text-truncate-end text-no-wrap text-align-x-left fill text-label-medium content-emphasis",
								Size = UDim2.new(1, 0, 0, 40),
								LayoutOrder = 1,
								Text = "Choose voice pack",
								testId = FFlagSquadsEnableFoundationTestIds
									and "--social-squad-voice-chat-menu--choose-voice-pack-button--label"
									or nil,
							}),

							OpenIcon = React.createElement(Foundation.Icon, {
								LayoutOrder = 2,
								name = "chevron-large-right",
							}),
						}
					),
				}
			)
			else nil,
	}
	return createElement(view, props, children2)
end

return SquadLobbyVoiceChatMenu