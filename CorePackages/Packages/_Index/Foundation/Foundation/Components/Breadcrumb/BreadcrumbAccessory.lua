local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BuilderIcons = require(parent.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox

local AvatarIcon = require(Foundation.Components.AvatarIcon)
local Icon = require(Foundation.Components.Icon)
local Image = require(Foundation.Components.Image)
local Types = require(Foundation.Components.Types)

local iconMigrationUtils = require(Foundation.Utility.iconMigrationUtils)
local isMigrated = iconMigrationUtils.isMigrated
local isBuilderOrMigratedIcon = iconMigrationUtils.isBuilderOrMigratedIcon

local AccessoryType = require(Foundation.Enums.AccessoryType)

local AvatarIconSize = require(Foundation.Enums.AvatarIconSize)

local IconSize = require(Foundation.Enums.IconSize)

local function BreadcrumbAccessory(props)
	local variant = props.variant
	local config
	if type(props.config) == "string" then
		config = { iconName = props.config }
	else
		config = props.config
	end

	if config.type == AccessoryType.Avatar then
		return React.createElement(AvatarIcon, {
			userId = config.userId,
			size = variant.avatarSize,
			LayoutOrder = props.LayoutOrder,
			testId = props.testId,
		})
	end

	local iconName = config.iconName
	if isBuilderOrMigratedIcon(iconName) then
		return React.createElement(Icon, {
			name = if isMigrated(iconName) then uiblox[iconName].name else iconName,
			variant = if isMigrated(iconName) then uiblox[iconName].variant else config.iconVariant,
			size = variant.iconSize,
			style = variant.style,
			LayoutOrder = props.LayoutOrder,
			testId = props.testId,
		})
	end

	return React.createElement(Image, {
		Image = iconName,
		tag = variant.tag,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	})
end

return React.memo(BreadcrumbAccessory)