local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local AccessoryType = require(Foundation.Enums.AccessoryType)
local AvatarIcon = require(Foundation.Components.AvatarIcon)
local Icon = require(Foundation.Components.Icon)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local useMetadataVariants = require(script.Parent.useMetadataVariants)

local function MetadataAccessoryElement(props)
	local variant = props.variant
	local config
	if type(props.config) == "string" then
		config = { iconName = props.config }
	else
		config = props.config
	end

	if config.type == AccessoryType.Avatar then
		return React.createElement(View, {
			tag = variant.avatarTag,
			LayoutOrder = props.LayoutOrder,
		}, {
			Avatar = React.createElement(AvatarIcon, {
				userId = config.userId,
				size = variant.avatarSize,
				testId = props.testId,
			}),
		})
	end

	return React.createElement(Icon, {
		name = config.iconName,
		variant = config.iconVariant,
		size = variant.iconSize,
		style = variant.style,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	})
end

return MetadataAccessoryElement