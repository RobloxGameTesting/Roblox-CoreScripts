local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BuilderIcons = require(parent.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox

local Icon = require(Foundation.Components.Icon)
local Image = require(Foundation.Components.Image)
local View = require(Foundation.Components.View)
local iconMigrationUtils = require(Foundation.Utility.iconMigrationUtils)
local useCumulativeBackground = require(Foundation.Utility.useCumulativeBackground)
local useTokens = require(Foundation.Providers.Style.useTokens)
local isMigrated = iconMigrationUtils.isMigrated
local isBuilderOrMigratedIcon = iconMigrationUtils.isBuilderOrMigratedIcon
local AvatarGroup = require(Foundation.Components.AvatarGroup)

local AvatarGroupType = require(Foundation.Enums.AvatarGroupType)

local useBackgroundStyle = require(Foundation.Providers.Style.BackgroundStyleContext).useBackgroundStyle

local Types = require(Foundation.Components.Types)

local useAccessoryVariants = require(script.Parent.useAccessoryVariants)

local ChipSize = require(Foundation.Enums.ChipSize)

local ReactionName = require(Foundation.Enums.ReactionName)

local images = {
	[ReactionName.Heart] = "reactions/heart",
	[ReactionName.Fire] = "reactions/fire",
	[ReactionName.LaughJoy] = "reactions/laughJoy",
	[ReactionName.Skull] = "reactions/skull",
	[ReactionName.Wow] = "reactions/wow",
	[ReactionName.Crying] = "reactions/crying",
	[ReactionName.ThumbsUp] = "reactions/thumbsUp",
}

local function AvatarGroupWrapper(props)
	local backgroundStyle = useBackgroundStyle()
	local clone = table.clone(props.config.props)
	clone.size = props.size
	clone.backplateStyle = useCumulativeBackground(backgroundStyle, props.chipBackgroundStyle)
	return React.createElement(AvatarGroup, clone)
end

local function Accessory(props)
	local tokens = useTokens()
	local result = React.useMemo(function()
		if type(props.config) == "string" then
			return {
				iconName = props.config,
				isCircular = false,
			}
		end
		return props.config
	end, { props.config })

	local accessoryVariants = useAccessoryVariants(
		tokens,
		props.size,
		props.isLeading,
		result.type == "AvatarGroup",
		props.isIconOnly
	)

	local children

	if result.type == "AvatarGroup" then
		children = React.createElement(AvatarGroupWrapper, props)
	elseif result.type == "ReactionGroup" then
		local children2 = {}
		for i = 1, math.min(#result.reactions, 3) do
			children2[i] = React.createElement(Image, {
				key = i,
				Image = images[result.reactions[i]],
				Size = accessoryVariants.accessory.Size,
				LayoutOrder = i,
				testId = `{props.testId}--reaction-{i}`,
			})
		end
		children = React.createElement(View, {
			tag = "row align-y-center auto-xy",
			layout = {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = accessoryVariants.reactions.gap,
				SortOrder = Enum.SortOrder.LayoutOrder,
			},
			testId = `{props.testId}--reaction-group`,
		}, children2)
	elseif isBuilderOrMigratedIcon(result.iconName) then
		children = React.createElement(Icon, {
			name = if isMigrated(result.iconName) then uiblox[result.iconName].name else result.iconName,
			variant = if isMigrated(result.iconName) then uiblox[result.iconName].variant else result.iconVariant,
			size = accessoryVariants.accessory.Size.Y.Offset,
			style = props.contentStyle,
		})
	else
		children = React.createElement(Image, {
			Image = result.iconName,
			Size = accessoryVariants.accessory.Size,
			imageStyle = props.contentStyle,
		})
	end

	return React.createElement(View, {
		tag = "auto-xy",
		padding = accessoryVariants.accessory.padding,
		onActivated = result.onActivated,

		isDisabled = props.isDisabled,
		LayoutOrder = if props.isLeading then 1 else 3,
		testId = props.testId,
	}, children)
end

return React.memo(Accessory)