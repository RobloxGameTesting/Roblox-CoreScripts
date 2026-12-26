local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local SduiCompat = require(parent.SduiCompat)

local SduiView = require(script.Parent.SduiView)
local SduiIcon = require(parent.SduiFoundation).SduiIcon

local function SduiCircleIcon(props)
	local tokens = useTokens()

	return React.createElement(SduiView, {
		tag = "radius-circle align-x-center align-y-center aspect-1-1",
		size = props.size or UDim2.fromScale(1, 1),
		backgroundStyle = props.backgroundStyle or tokens.Color.Surface.Surface_100,
		layoutOrder = props.layoutOrder,
		testId = props.testId,
	}, {
		Icon = if props.iconName
			then React.createElement(SduiIcon, {
				name = props.iconName,
				size = props.iconSize,
				testId = if props.testId then props.testId .. "-icon" else nil,
			})
			else nil,
	})
end

return React.memo(SduiCircleIcon)