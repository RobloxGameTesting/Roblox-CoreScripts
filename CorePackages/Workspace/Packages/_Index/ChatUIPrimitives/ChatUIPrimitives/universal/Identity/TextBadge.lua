local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local function TextBadge(props)
	local tokens = Foundation.Hooks.useTokens()
	local backgroundStyle = React.useMemo(function()
		return { Color3 = props.color, Transparency = 0 }
	end, { props.color })

	local emphasis = tokens.LightMode.Content.Emphasis
	local contentEmphasis = tokens.DarkMode.Content.Emphasis

	local success, result = pcall(function()
		return props.color:GetContrastingColor(emphasis.Color3, contentEmphasis.Color3)
	end)
	local textStyle = if success and result == emphasis.Color3 then emphasis else contentEmphasis

	return React.createElement(Foundation.View, {
		tag = "auto-xy padding-x-xsmall padding-y-xxsmall radius-small",
		backgroundStyle = backgroundStyle,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	}, {
		Label = React.createElement(Foundation.Text, {
			tag = "auto-xy text-caption-medium",
			Text = props.text,
			textStyle = textStyle,
		}),
	})
end

return React.memo(TextBadge)