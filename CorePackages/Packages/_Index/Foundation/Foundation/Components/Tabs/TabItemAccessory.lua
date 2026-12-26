local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local AccessoryType = require(Foundation.Enums.AccessoryType)
local Badge = require(Foundation.Components.Badge)
local BuilderIcons = require(parent.BuilderIcons)
local Icon = require(Foundation.Components.Icon)
local IconSize = require(Foundation.Enums.IconSize)
local Image = require(Foundation.Components.Image)
local StatusIndicator = require(Foundation.Components.StatusIndicator)
local StatusIndicatorShape = require(Foundation.Enums.StatusIndicatorShape)
local StatusIndicatorVariant = require(Foundation.Enums.StatusIndicatorVariant)
local Types = require(Foundation.Components.Types)
local getIconScale = require(Foundation.Utility.getIconScale)
local iconMigrationUtils = require(Foundation.Utility.iconMigrationUtils)
local isMigrated = iconMigrationUtils.isMigrated
local isBuilderOrMigratedIcon = iconMigrationUtils.isBuilderOrMigratedIcon

local uiblox = BuilderIcons.Migration.uiblox

local function resolve(iconName, iconName2, iconName3, data)
	local v
	if iconName3 ~= nil then
		v = if typeof(iconName3) == "string"
			then { iconName = iconName3 }
			else { iconName = iconName3.name, iconVariant = iconName3.variant }
	elseif typeof(iconName) == "string" then
		v = { iconName = iconName }
	else
		v = iconName
	end

	if data ~= nil then
		return v, {
			type = AccessoryType.StatusIndicator,
			variant = data.variant,
			shape = data.shape,
			value = data.value,
			max = data.max,
		}
	end
	if typeof(iconName2) == "string" then return v, { iconName = iconName2 } end

	return v, iconName2
end

local function TabItemAccessory(props)
	local accessory = props.accessory

	if accessory.type == AccessoryType.Badge then
		return React.createElement(Badge, {
			text = accessory.text,
			icon = accessory.icon,
			variant = accessory.variant,
			LayoutOrder = props.LayoutOrder,
			testId = props.testId,
		})
	elseif accessory.type == AccessoryType.StatusIndicator then
		return React.createElement(
			StatusIndicator,
			if accessory.value then {
				value = accessory.value,
				variant = accessory.variant,
				max = accessory.max,
				LayoutOrder = props.LayoutOrder,
				testId = props.testId,
			} else {
				variant = accessory.variant,
				shape = accessory.shape,
				LayoutOrder = props.LayoutOrder,
				testId = props.testId,
			}
		)
	end

	if isBuilderOrMigratedIcon(accessory.iconName) then
		return React.createElement(Icon, {
			name = if isMigrated(accessory.iconName) then uiblox[accessory.iconName].name else accessory.iconName,
			variant =
				if isMigrated(accessory.iconName) then uiblox[accessory.iconName].variant else accessory.iconVariant,
			size = props.iconSize,
			style = props.contentStyle,
			LayoutOrder = props.LayoutOrder,
			testId = props.testId,
		})
	end

	local iconScale, scale = getIconScale(accessory.iconName, props.iconSize)
	if iconScale then
		return React.createElement(Image, {
			Image = accessory.iconName,
			Size = UDim2.fromOffset(iconScale.X, iconScale.Y),
			imageStyle = props.contentStyle,
			scale = scale,
			LayoutOrder = props.LayoutOrder,
			testId = props.testId,
		})
	end

	return nil
end

return {
	resolve = resolve,
	TabItemAccessory = TabItemAccessory,
}