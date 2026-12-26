local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BuilderIcons = require(parent.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox

local Icon = require(Foundation.Components.Icon)
local Image = require(Foundation.Components.Image)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local iconMigrationUtils = require(Foundation.Utility.iconMigrationUtils)
local useTokens = require(Foundation.Providers.Style.useTokens)
local isMigrated = iconMigrationUtils.isMigrated
local isBuilderOrMigratedIcon = iconMigrationUtils.isBuilderOrMigratedIcon
local StateLayerAffordance = require(parent.Foundation.Enums.StateLayerAffordance)

local AccessoryType = require(Foundation.Enums.AccessoryType)

local Avatar = require(Foundation.Components.Avatar)

local useListAccessoryVariants = require(script.Parent.useListAccessoryVariants)

local InputSize = require(Foundation.Enums.InputSize)

local function ListAccessory(props)
	local tokens = useTokens()
	local result = React.useMemo(function()
		if type(props.config) == "string" then
			return { iconName = props.config }
		end
		return props.config
	end, { props.config })

	local v
	if result.type == AccessoryType.Avatar then
		v = AccessoryType.Avatar
	elseif type(props.config) == "string" or isBuilderOrMigratedIcon(result.iconName) then
		v = AccessoryType.Icon
	else
		v = AccessoryType.Media
	end

	local listAccessoryVariants = useListAccessoryVariants(tokens, props.size, v)

	local children
	if result.type == AccessoryType.Avatar then
		children = React.createElement(Avatar, {
			userId = result.userId,
			backplateStyle = tokens.Color.Shift.Shift_200,
			size = props.size,
		})
	elseif isBuilderOrMigratedIcon(result.iconName) then
		children = React.createElement(Icon, {
			name = if isMigrated(result.iconName) then uiblox[result.iconName].name else result.iconName,
			variant = if isMigrated(result.iconName) then uiblox[result.iconName].variant else result.iconVariant,
			size = listAccessoryVariants.accessory.Size.Y.Offset,
		})
	else
		children = React.createElement(Image, {
			Image = result.iconName,
			Size = listAccessoryVariants.accessory.Size,
			cornerRadius = listAccessoryVariants.accessory.cornerRadius,
		})
	end

	return React.createElement(View, {
		Size = listAccessoryVariants.container.Size,
		tag = "align-x-center align-y-center",
		stateLayer = { affordance = StateLayerAffordance.None },
		isDisabled = props.isDisabled,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	}, children)
end

return React.memo(ListAccessory)