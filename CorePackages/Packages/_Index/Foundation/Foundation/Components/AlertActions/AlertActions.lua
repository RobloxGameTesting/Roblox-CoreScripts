local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local Button = require(Foundation.Components.Button)
local InputSize = require(Foundation.Enums.InputSize)
local Logger = require(Foundation.Utility.Logger)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local AlertConstants = require(script.Parent.AlertConstants)
local MAX_ACTION_COUNT = AlertConstants.MAX_ACTION_COUNT

local v = { testId = "--foundation-alert-actions" }

local function AlertActions(p)
	local result = withDefaults(p, v)
	React.useEffect(function()
		if result.actions and #result.actions > MAX_ACTION_COUNT then
			Logger:warning(`Alert components only support up to {MAX_ACTION_COUNT} actions`)
		end
	end, { result.actions })

	local children = React.useMemo(function()
		if result.actions and #result.actions > 0 then
			local children = {}
			for layoutOrder, action in result.actions do
				if layoutOrder > MAX_ACTION_COUNT then
					break
				end

				local joined = Dash.join(action, {
					LayoutOrder = layoutOrder,
					size = InputSize.Small,
					testId = `{result.testId}--action-{layoutOrder}`,
				})
				children["ActionButton" .. layoutOrder] = React.createElement(Button, joined)
			end
			return children
		end
		return nil
	end, { result.actions, result.testId })

	if not children then
		return nil
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = result.tag or "auto-xy row gap-small",
			padding = result.padding,
		}),
		children
	)
end

return React.memo(AlertActions)