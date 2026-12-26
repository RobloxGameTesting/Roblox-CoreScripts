local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local SduiCompat = require(parent.SduiCompat)

local function SduiPlaceholder(props)
	local tokens = useTokens()

	local backgroundStyle = props.backgroundStyle or tokens.Color.Surface.Surface_200
	local cornerRadius = props.cornerRadius or UDim.new(0, tokens.Radius.Medium)
	local flag = cornerRadius.Offset > 0 or cornerRadius.Scale > 0

	return React.createElement("Frame", {
		AnchorPoint = props.anchorPoint,
		AutomaticSize = props.automaticSize,
		BackgroundColor3 = backgroundStyle.Color3,
		BackgroundTransparency = props.transparencyBinding or 0,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		Size = props.size or UDim2.fromScale(1, 0),
		ZIndex = props.zIndex,
		[React.Tag] = if props.testId then `data-testid={props.testId}` else nil,
	}, {
		UICorner = if flag then React.createElement("UICorner", { CornerRadius = cornerRadius }) else nil,
	})
end

return React.memo(SduiPlaceholder)