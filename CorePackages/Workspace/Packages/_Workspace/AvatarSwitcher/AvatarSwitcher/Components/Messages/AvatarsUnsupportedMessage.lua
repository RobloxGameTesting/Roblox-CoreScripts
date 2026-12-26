local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local MessageCard = require(AvatarSwitcher.Components.Messages.MessageCard)
local ExperienceAvatarSupportType = require(AvatarSwitcher.Enums.ExperienceAvatarSupportType)
local getAvatarSwitcherStore = require(AvatarSwitcher.Stores.getAvatarSwitcherStore)

local FFlagAvatarSwitcherUiFixes = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherUiFixes

local function AvatarsUnsupportedMessage(props)
	local signalState = useSignalState(getAvatarSwitcherStore)
	local signalState2 = useSignalState(signalState.getExperienceAvatarSupportType)

	local localization = useLocalization(if FFlagAvatarSwitcherUiFixes then {
		messageHeader = "Feature.AvatarSwitcher.Heading.PresetAvatars",
	} else {
		messageHeader = "Feature.AvatarSwitcher.Heading.Unsupported",
		messageContent = "Feature.AvatarSwitcher.Message.Unsupported",
	})

	if signalState2 ~= ExperienceAvatarSupportType.NoSupport then
		return nil
	end

	return (React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
	}, {
		WarningMessage = React.createElement(MessageCard, {
			icon = "Info",
			headerText = localization.messageHeader,
			contentText = if FFlagAvatarSwitcherUiFixes then nil else localization.messageContent,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}),
	}))
end

return AvatarsUnsupportedMessage