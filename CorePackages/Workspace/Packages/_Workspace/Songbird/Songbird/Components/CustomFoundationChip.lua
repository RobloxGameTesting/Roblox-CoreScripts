local Songbird = script:FindFirstAncestor("Songbird")
local parent = Songbird.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local useTokens = Foundation.Hooks.useTokens
local useCursor = Foundation.Hooks.useCursor
local Icon = Foundation.Icon
local View = Foundation.View
local Text = Foundation.Text
local withDefaults = Foundation.Utility.withDefaults
local withCommonProps = Foundation.Utility.withCommonProps

local IconSize = Foundation.Enums.IconSize
local IconPosition = Foundation.Enums.IconPosition
local StateLayerMode = Foundation.Enums.StateLayerMode
local CursorType = Foundation.Enums.CursorType

local options = {
	isDisabled = false,
	isChecked = false,
}

local function Chip(p, ref)
	local result = withDefaults(p, options)

	local tokens = useTokens()
	local selectionImageObject = useCursor(CursorType.SmallPill)

	local result2 = React.useMemo(function()
		if typeof(result.icon) == "string" then
			return {
				name = result.icon,
				position = IconPosition.Left,
			}
		end
		return result.icon
	end, { result.icon })

	local v
	if result.isChecked then
		v = tokens.Color.ActionSubEmphasis.Foreground
	else
		v = tokens.Color.Content.Emphasis
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			GroupTransparency = if result.isDisabled then 0.5 else nil,
			selection = {
				Selectable = not result.isDisabled,
				SelectionImageObject = selectionImageObject,
			},
			onActivated = result.onActivated,
			isDisabled = result.isDisabled,
			stateLayer = { mode = StateLayerMode.Inverse },
			tag = {
				["row gap-xsmall size-0-800 padding-medium auto-x align-y-center align-x-center clip radius-circle"] = true,
				["bg-action-sub-emphasis"] = result.isChecked,
				["bg-shift-200"] = not result.isChecked,
			},
			ref = ref,
		}),
		{
			Icon = if result2
				then React.createElement(Icon, {
					name = result2.name,
					size = IconSize.Small,
					style = v,
					LayoutOrder = if result2.position == IconPosition.Left then 1 else 3,
				})
				else nil,

			Text = if result.text and result.text ~= ""
				then React.createElement(Text, {
					Text = result.text,
					textStyle = v,
					LayoutOrder = 2,
					tag = "auto-x size-0-full shrink text-caption-large text-truncate-end",
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(Chip))