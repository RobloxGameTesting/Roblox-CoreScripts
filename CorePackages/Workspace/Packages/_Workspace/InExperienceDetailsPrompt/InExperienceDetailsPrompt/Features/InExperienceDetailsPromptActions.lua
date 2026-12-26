local InExperienceDetailsPrompt = script:FindFirstAncestor("InExperienceDetailsPrompt")
local parent = InExperienceDetailsPrompt.Parent
local React = require(parent.React)
local DataHydration = require(parent.DataHydration)
local LaunchErrorLocalizationKeys = require(parent.GameLaunch).LaunchErrorLocalizationKeys
local useLocalization = require(parent.Localization).Hooks.useLocalization
local InExperienceDetailsPromptPlayButton = require(script.Parent.InExperienceDetailsPromptPlayButton)

local Foundation = require(parent.Foundation)
local Sheet = Foundation.Sheet
local View = Foundation.View
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local FFlagLuaAppIedpFixPlayButton = require(parent.SharedFlags).FFlagLuaAppIedpFixPlayButton

local function InExperienceDetailsPromptActions(props)
	local tokens = useTokens()

	local playabilityError
	if props.playability and not props.playability.isPlayable and props.playability.playabilityStatus then
		playabilityError = LaunchErrorLocalizationKeys[props.playability.playabilityStatus]
	end

	local localization = useLocalization({
		playButtonUnavailable = "Feature.ExperienceDetails.PlayButtonText.Unavailable",
		playabilityError = playabilityError,
	})

	local createElement = React.createElement
	local actions = Sheet.Actions
	local reactCreateElement = React.createElement

	local props2 = { tag = "col gap-small size-full-0 auto-y" }

	local children

	if FFlagLuaAppIedpFixPlayButton then
		children = {
			PlayButton = React.createElement(InExperienceDetailsPromptPlayButton, {
				playability = props.playability,
				onJoin = props.onJoin,
				rootPlaceId = props.rootPlaceId,
				playabilityRetrievalStatus = props.playabilityRetrievalStatus,
				playButtonUnavailableText = localization.playButtonUnavailable,
			}),
			Text = if props.playability and not props.playability.isPlayable and localization.playabilityError
				then React.createElement(Text, {
					LayoutOrder = 2,
					Text = localization.playabilityError,
					tag = "text-body-small content-default text-truncate-split auto-xy",
				})
				else nil,
		}
	elseif props.playability then
		children = {
			PlayButton = React.createElement(Button, {
				LayoutOrder = 1,
				width = UDim.new(1, 0),
				text = if props.playability.isPlayable then nil else localization.playButtonUnavailable,
				icon = if props.playability.isPlayable then IconName.PlayLarge else IconName.CircleSlash,
				variant = if props.playability.isPlayable then ButtonVariant.Emphasis else ButtonVariant.Standard,
				onActivated = props.onJoin,
				isDisabled = not props.playability.isPlayable,
			}),
			Text = if not props.playability.isPlayable and localization.playabilityError
				then React.createElement(Text, {
					LayoutOrder = 2,
					Text = localization.playabilityError,
					tag = "text-body-small content-default text-truncate-split auto-xy",
				})
				else nil,
		}
	else
		children = {
			PlayButton = if props.playabilityRetrievalStatus == DataHydration.DataStatus.Failed
				then React.createElement(Button, {
					LayoutOrder = 1,
					width = UDim.new(1, 0),
					icon = IconName.PlayLarge,
					variant = ButtonVariant.Emphasis,
					onActivated = props.onJoin,
				})
				else React.createElement(Skeleton, {
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, tokens.Size.Size_1000),
					radius = Radius.Medium,
				}),
		}
	end

	local children2 = {
		View = reactCreateElement(View, props2, children),
	}
	return createElement(actions, nil, children2)
end

return InExperienceDetailsPromptActions