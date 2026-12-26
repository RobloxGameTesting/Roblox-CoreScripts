local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BuilderIcons = require(parent.BuilderIcons)
local Font = BuilderIcons.Font
local IconVariant = BuilderIcons.IconVariant

local IconSize = require(Foundation.Enums.IconSize)
local Image = require(Foundation.Components.Image)
local Text = require(Foundation.Components.Text)

local Flags = require(Foundation.Utility.Flags)
local Logger = require(Foundation.Utility.Logger)
local devAssert = require(Foundation.Utility.devAssert)
local isBuilderIcon = require(Foundation.Utility.isBuilderIcon)
local migrateFontSize = require(script.Parent.migrateFontSize)
local migrateIconName = require(script.Parent.migrateIconName)
local useIconSize = require(Foundation.Utility.useIconSize)
local useTextSizeOffset = require(Foundation.Providers.Style.useTextSizeOffset)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local Types = require(Foundation.Components.Types)

local v = {
	size = IconSize.Medium,
	variant = IconVariant.Regular,
	testId = "--foundation-icon",
}

local function Icon(props, ref)
	local result = withDefaults(props, v)
	local tokens = useTokens()
	local textSizeOffset = useTextSizeOffset()
	local result2 = migrateIconName(result.name)
	local size = useIconSize(result.size, isBuilderIcon(result.name))

	local variant = result.variant
	local name = result.name
	local offset = if typeof(size) ~= "table" then size.Y.Offset else nil
	local flag = false

	if not isBuilderIcon(name) and result2 then
		if typeof(size) == "table" then
			if Flags.FoundationDevOnlyPropAsserts then
				devAssert(
					false,
					"Binding size isn't supported when migrating a UIBlox icon, use Builder Icons directly"
				)
			else
				error("Binding size isn't supported when migrating a UIBlox icon, use Builder Icons directly")
			end
		else
			variant = result2.variant or variant
			name = result2.name
			offset = migrateFontSize(offset, tokens)
			flag = true
		end
	end

	local style = result.style or tokens.Color.Content.Default

	if not isBuilderIcon(name) and not flag then
		if props.variant ~= nil then
			Logger:warning("variant is not supported when using FoundationImages, consider using BuilderIcons")
		end
		return (React.createElement(
			Image,
			withCommonProps(result, {
				imageStyle = style,
				Image = name,
				Size = size,
				ref = ref,
				Rotation = result.Rotation,
			}),
			result.children
		))
	end
	return React.createElement(
		Text,
		withCommonProps(result, {
			textStyle = style,
			Text = name,
			fontStyle = {
				Font = Font[variant],
				FontSize = offset,
			},
			TextScaled = typeof(size) == "table",
			Size = size,
			ref = ref,
			Rotation = result.Rotation,
		}),
		{
			UITextSizeConstraint = if textSizeOffset > 0 and offset
				then React.createElement("UITextSizeConstraint", { MaxTextSize = offset })
				else nil,

			Children = React.createElement(React.Fragment, nil, result.children),
		}
	)
end

return React.memo(React.forwardRef(Icon))