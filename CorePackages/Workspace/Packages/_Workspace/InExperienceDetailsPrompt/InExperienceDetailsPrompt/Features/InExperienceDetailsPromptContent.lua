local InExperienceDetailsPrompt = script:FindFirstAncestor("InExperienceDetailsPrompt")
local parent = InExperienceDetailsPrompt.Parent
local React = require(parent.React)
local DataHydration = require(parent.DataHydration)

local Foundation = require(parent.Foundation)
local Badge = Foundation.Badge
local Chip = Foundation.Chip
local Enums = Foundation.Enums
local BadgeVariant = Enums.BadgeVariant
local ScrollView = Foundation.ScrollView
local Visibility = Foundation.Enums.Visibility
local useTokens = Foundation.Hooks.useTokens

local defineFastFlag = game:DefineFastFlag("LuaAppIedpSwitchChipToBadge", false)

local function InExperienceDetailsPromptContent(props)
	local tokens = useTokens()

	return React.createElement(ScrollView, {
		tag = "size-full-0 auto-y",
		ClipsDescendants = false,
		layout = {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, tokens.Gap.Small),
		},
		scroll = {
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			AutomaticSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.X,
			scrollBarVisibility = Visibility.None,
		},
	}, {
		AgeRecommendation = if props.ageRecommendation and props.ageRecommendation.displayNameWithHeaderShort
			then (if defineFastFlag then React.createElement(Badge, {
				text = props.ageRecommendation.displayNameWithHeaderShort,
				LayoutOrder = 1,
				variant = BadgeVariant.Neutral,
			}) else React.createElement(Chip, {
				text = props.ageRecommendation.displayNameWithHeaderShort,
				LayoutOrder = 1,
				onActivated = function() end,
				Selectable = false,
			}))
			else nil,

		Rating = if props.rating
			then (if defineFastFlag then React.createElement(Badge, {
				text = props.rating,
				LayoutOrder = 2,
				variant = BadgeVariant.Neutral,
				icon = {
					name = Enums.IconName.ThumbUp,
					variant = Enums.IconVariant.Filled,
					position = Enums.IconPosition.Left,
				},
			}) else React.createElement(Chip, {
				text = props.rating,
				LayoutOrder = 2,
				leading = {
					iconName = Enums.IconName.ThumbUp,
					iconVariant = Enums.IconVariant.Filled,
				},
				onActivated = function() end,
				Selectable = false,
			}))
			else nil,
	})
end

return InExperienceDetailsPromptContent