local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Components = Foundation.Components
local Text = require(Components.Text)
local Types = require(Components.Types)
local View = require(Components.View)

local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local InputPlacement = require(Foundation.Enums.InputPlacement)
local InputSize = require(Foundation.Enums.InputSize)

local InputGroupContext = require(script.Parent.InputGroupContext)
local useInputGroupVariants = require(script.Parent.useInputGroupVariants)

local v = {
	size = InputSize.Medium,
	placement = InputPlacement.Start,
	testId = "--foundation-internal-input-group",
}

local function InternalInputGroup(input, ref)
	local result = withDefaults(input, v)
	local tokens = useTokens()
	local inputGroupVariants = useInputGroupVariants(tokens, result.size)

	local value = React.useMemo(function()
		return {
			size = result.size,
			placement = result.placement,
		}
	end, { result.size, result.placement })

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = inputGroupVariants.container.tag,
			ref = ref,
		}),
		{
			InputGroupContext = React.createElement(InputGroupContext.Provider, { value = value }, {
				GroupLabel = if result.legend ~= nil and result.legend ~= ""
					then React.createElement(Text, {
						Text = result.legend,
						tag = inputGroupVariants.legend.tag,
						testId = `{result.testId}--label`,
						LayoutOrder = 0,
					})
					else nil,

				Children = React.createElement(View, {
					tag = inputGroupVariants.children.tag,
					LayoutOrder = 1,
				}, result.children),
			}),
		}
	)
end

return React.memo(React.forwardRef(InternalInputGroup))