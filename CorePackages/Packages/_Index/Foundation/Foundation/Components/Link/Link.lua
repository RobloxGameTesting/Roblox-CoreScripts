local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local ControlState = require(Foundation.Enums.ControlState)

local InputSize = require(Foundation.Enums.InputSize)

local LinkVariant = require(Foundation.Enums.LinkVariant)

local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local TextOverflow = require(Foundation.Enums.TextOverflow)

local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local escapeRichText = require(Foundation.Utility.escapeRichText)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local useLinkVariants = require(script.Parent.useLinkVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)

local set = {
	[ControlState.Hover] = true,
	[ControlState.Pressed] = true,
	[ControlState.Selected] = true,
	[ControlState.SelectedPressed] = true,
}

local v = {
	variant = LinkVariant.Standard,
	size = InputSize.Medium,
	hasUnderline = false,
	textOverflow = TextOverflow.None,
	testId = "--foundation-link",
}

local function Link(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local linkVariants = useLinkVariants(tokens, result.size, result.variant, result.textOverflow)

	local style = linkVariants.content.style

	local state, setState = React.useState(false)
	local onStateChanged = React.useCallback(function(key)
		setState(set[key] == true)
	end, {})

	local cursor = React.useMemo(function()
		return {
			radius = UDim.new(0, tokens.Radius.XSmall),
			offset = tokens.Size.Size_50,
			borderWidth = tokens.Stroke.Standard,
		}
	end, { tokens })

	local hasUnderline = result.hasUnderline or state

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = linkVariants.container.tag,
			cursor = cursor,
			stateLayer = { affordance = StateLayerAffordance.None },
			onActivated = result.onActivated,
			onStateChanged = onStateChanged,
			selection = {
				Selectable = result.Selectable,
				NextSelectionUp = result.NextSelectionUp,
				NextSelectionDown = result.NextSelectionDown,
				NextSelectionLeft = result.NextSelectionLeft,
				NextSelectionRight = result.NextSelectionRight,
			},
			ref = ref,
		}),
		{
			Text = React.createElement(Text, {
				Text = if hasUnderline then `<u>{escapeRichText(result.text)}</u>` else result.text,
				RichText = hasUnderline,
				tag = linkVariants.text.tag,
				textStyle = {
					Color3 = style.Color3,
					Transparency = style.Transparency,
				},
				LayoutOrder = 1,
				testId = `{result.testId}--text`,
			}),
		}
	)
end

return React.memo(React.forwardRef(Link))