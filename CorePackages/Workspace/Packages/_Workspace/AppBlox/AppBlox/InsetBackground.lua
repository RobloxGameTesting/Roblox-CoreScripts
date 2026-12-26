local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Display = require(parent.Display)
local useSignalState = require(parent.SignalsReact).useSignalState
local useTokens = require(parent.Foundation).Hooks.useTokens

local function InsetBackground(props)
	local signalState = useSignalState(Display.GetDisplayStore().getGuiInset)
	local signalState2
	if props.excludeGlobalGuiInset then
		signalState2 = { left = 0, top = 0, right = 0, bottom = 0 }
	else
		signalState2 = signalState
	end

	local signalState3 = useSignalState(Display.GetDisplayStore().getDeviceSafePadding)
	local tokens = useTokens()

	local joined = Cryo.Dictionary.join({
		BackgroundTransparency = tokens.Color.Surface.Surface_0.Transparency,
		BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
		BorderSizePixel = 0,
	}, props.frameProps or {})

	local xOffset = signalState2.left + signalState3.left
	local xOffset2 = signalState2.right + signalState3.right
	local yOffset = signalState2.top + signalState3.top
	local yOffset2 = signalState2.bottom + signalState3.bottom

	local joined2 = Cryo.Dictionary.join({
		Position = UDim2.new(0, if props.directions.left then -xOffset else 0, 0, -yOffset),
		Size = UDim2.new(
			1,
			(if props.directions.left then xOffset else 0) + (if props.directions.right then xOffset2 else 0),
			0,
			yOffset
		),
	}, Cryo.Dictionary.join(joined, props.topFrameProps or {}))
	local joined3 = Cryo.Dictionary.join({
		Position = UDim2.new(0, if props.directions.left then -xOffset else 0, 1, 0),
		Size = UDim2.new(
			1,
			(if props.directions.left then xOffset else 0) + (if props.directions.right then xOffset2 else 0),
			0,
			yOffset2
		),
	}, Cryo.Dictionary.join(joined, props.bottomFrameProps or {}))
	local joined4 = Cryo.Dictionary.join({
		Position = UDim2.new(0, -xOffset, 0, if props.directions.top then -yOffset else 0),
		Size = UDim2.new(
			0,
			xOffset,
			1,
			(if props.directions.top then yOffset else 0) + (if props.directions.bottom then yOffset2 else 0)
		),
	}, Cryo.Dictionary.join(joined, props.leftFrameProps or {}))
	local joined5 = Cryo.Dictionary.join({
		Position = UDim2.new(1, 0, 0, if props.directions.top then -yOffset else 0),
		Size = UDim2.new(
			0,
			xOffset2,
			1,
			(if props.directions.top then yOffset else 0) + (if props.directions.bottom then yOffset2 else 0)
		),
	}, Cryo.Dictionary.join(joined, props.rightFrameProps or {}))

	return React.createElement(React.Fragment, nil, {
		InsetBackgroundTop = if props.directions.top and yOffset > 0 then React.createElement("Frame", joined2) else nil,

		InsetBackgroundBottom =
			if props.directions.bottom and yOffset2 > 0 then React.createElement("Frame", joined3) else nil,

		InsetBackgroundLeft =
			if props.directions.left and xOffset > 0 then React.createElement("Frame", joined4) else nil,

		InsetBackgroundRight =
			if props.directions.right and xOffset2 > 0 then React.createElement("Frame", joined5) else nil,
	})
end

return InsetBackground