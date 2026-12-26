local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Avatar = require(Foundation.Components.Avatar)
local Badge = require(Foundation.Components.Badge)
local Icon = require(Foundation.Components.Icon)
local Image = require(Foundation.Components.Image)
local StatusIndicator = require(Foundation.Components.StatusIndicator)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local iconMigrationUtils = require(Foundation.Utility.iconMigrationUtils)
local isBuilderOrMigratedIcon = iconMigrationUtils.isBuilderOrMigratedIcon
local normalizeIconName = iconMigrationUtils.normalizeIconName

local PresentationContext = require(Foundation.Providers.Style.PresentationContext)
local Tokens = require(Foundation.Providers.Style.Tokens)

local AccessoryType = require(Foundation.Enums.AccessoryType)
local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local InputSize = require(Foundation.Enums.InputSize)

local value = { colorNamespace = ColorNamespace.Color, isIconSize = true }

local function Accessory(props)
	local accessory = props.accessory
	if accessory == nil then
		return nil
	end

	local tag = `align-x-center align-y-center {props.iconVariant.tag}`

	if accessory.type == AccessoryType.Avatar then
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			tag = tag,
			testId = props.testId,
		}, {
			Avatar = React.createElement(PresentationContext.Provider, { value = value }, {
				Avatar = React.createElement(Avatar, {
					userId = accessory.userId,
					backplateStyle = props.tokens.Color.Shift.Shift_200,
					size = props.size,
				}),
			}),
		})
	elseif accessory.type == AccessoryType.Hint then
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			tag = "row align-y-center auto-xy padding-x-xsmall radius-small bg-shift-200",
			testId = props.testId,
		}, {
			Text = React.createElement(Text, {
				Text = accessory.text,
				tag = "auto-xy text-caption-medium content-muted",
			}),
		})
	elseif accessory.type == AccessoryType.Badge then
		return React.createElement(Badge, {
			LayoutOrder = props.LayoutOrder,
			text = accessory.text,
			icon = accessory.icon,
			variant = accessory.variant,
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

	if not isBuilderOrMigratedIcon(accessory.iconName) then
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			tag = tag,
			testId = props.testId,
		}, {
			Media = React.createElement(Image, {
				Image = accessory.iconName,
				ScaleType = Enum.ScaleType.Crop,
				tag = "size-full-full radius-xsmall",
				testId = `{props.testId}--media`,
			}),
		})
	end

	local iconName = normalizeIconName(accessory.iconName)

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = tag,
		testId = props.testId,
	}, {
		Icon = React.createElement(Icon, {
			name = iconName.name,
			variant = iconName.variant or accessory.iconVariant,
			style = props.iconVariant.style,
			size = props.iconVariant.size,
		}),
	})
end

return Accessory