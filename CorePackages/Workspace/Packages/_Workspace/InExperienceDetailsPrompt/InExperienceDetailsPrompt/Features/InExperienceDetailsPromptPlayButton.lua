local InExperienceDetailsPrompt = script:FindFirstAncestor("InExperienceDetailsPrompt")
local parent = InExperienceDetailsPrompt.Parent
local React = require(parent.React)
local DataHydration = require(parent.DataHydration)

local Foundation = require(parent.Foundation)
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens

local function InExperienceDetailsPromptPlayButton(props)
	local tokens = useTokens()

	if
		not (
			props.rootPlaceId
			and (props.playability or props.playabilityRetrievalStatus == DataHydration.DataStatus.Failed)
		)
	then
		return React.createElement(Skeleton, {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, tokens.Size.Size_1000),
			radius = Radius.Medium,
		})
	end

	if not props.playability then
		return React.createElement(Button, {
			LayoutOrder = 1,
			width = UDim.new(1, 0),
			icon = IconName.PlayLarge,
			variant = ButtonVariant.Emphasis,
			onActivated = props.onJoin,
		})
	end

	return React.createElement(Button, {
		LayoutOrder = 1,
		width = UDim.new(1, 0),
		text = if props.playability.isPlayable then nil else props.playButtonUnavailableText,
		icon = if props.playability.isPlayable then IconName.PlayLarge else IconName.CircleSlash,
		variant = if props.playability.isPlayable then ButtonVariant.Emphasis else ButtonVariant.Standard,
		onActivated = props.onJoin,
		isDisabled = not props.playability.isPlayable,
	})
end

return InExperienceDetailsPromptPlayButton