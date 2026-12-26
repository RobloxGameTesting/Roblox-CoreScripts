local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local RichText = require(RecycledInlineLayout.Utils.RichText)
local TextBase = require(RecycledInlineLayout.Leaves.TextBase)
local useTestId = require(RecycledInlineLayout.Utils.useTestId)

local function TextView(props)
	local props2 = TextBase.foundationProps(props, Foundation.Hooks.useTokens())
	props2.Size = UDim2.fromScale(1, 1)
	local ref = TextBase.useLineHeight(props.fontStyle)
	props2.ref = ref
	useTestId(props.testId, { ref })

	local joinedBindings = React.joinBindings({ text = props.Text, tags = props.EngineTags, markup = props.Markup })
	props2.Text = joinedBindings:map(function(data)
		if data.markup ~= nil then
			return data.markup
		end
		return RichText.format(data.text or "", data.tags)
	end)
	props2.RichText = joinedBindings:map(function(value)
		return value.markup ~= nil or RichText.hasTags(value.tags)
	end)
	local strokeStyle = props.strokeStyle
	props2.children = {
		Stroke = React.createElement("UIStroke", {
			Enabled = strokeStyle:map(function(value)
				return value ~= nil
			end),
			Color = strokeStyle:map(function(value)
				return if value and value.Color3 then value.Color3 else Color3.new(0, 0, 0)
			end),
			Transparency = strokeStyle:map(function(value)
				return if value and value.Transparency then value.Transparency else 0
			end),
			Thickness = props.strokeThickness:map(function(value: number?)
				return value or 1
			end),
		}),
	}
	return React.createElement(Foundation.Text, props2)
end

return React.memo(TextView)