local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Icon = require(Foundation.Components.Icon)
local View = require(Foundation.Components.View)

local IconSize = require(Foundation.Enums.IconSize)

local Types = require(Foundation.Components.Types)
local useRotation = require(Foundation.Utility.useRotation)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	size = IconSize.Large,
	testId = "--foundation-loading",
}

local function Loading(p, ref)
	local result = withDefaults(p, v)
	local rotation = useRotation()
	local tokens = useTokens()

	local props = {
		name = "icons/graphic/loadingspinner",
		size = result.size,
		style = tokens.DarkMode.Content.Emphasis,
		Rotation = rotation,
		ref = ref,
		testId = `{result.testId}--icon`,
	}

	return React.createElement(
		View,
		withCommonProps(result, { tag = "auto-xy" }),
		{
			Icon = React.createElement(Icon, props),
		}
	)
end

return React.memo(React.forwardRef(Loading))