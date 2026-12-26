local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local Foundation = require(parent.Foundation)
local SduiCompat = require(parent.SduiCompat)

local usePreferences = Foundation.Hooks.usePreferences
local usePulseBinding = Foundation.Hooks.usePulseBinding
local useTokens = Foundation.Hooks.useTokens
local useClock = ReactUtils.useClock

local white = Color3.new(1, 1, 1)

local function generateShimmerGradient(color: Color3): ColorSequence
	local color2 = color:Lerp(Color3.new(0, 0, 0), 0.2)
	local color3 = color:Lerp(Color3.new(1, 1, 1), 0.8)

	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, color),
		ColorSequenceKeypoint.new(0.25, color2),
		ColorSequenceKeypoint.new(0.5, color3),
		ColorSequenceKeypoint.new(0.75, color2),
		ColorSequenceKeypoint.new(1, color),
	})
end

local function useShimmerText(props)
	local preferences = usePreferences()
	local tokens = useTokens()
	local clock = useClock()
	local pulseBinding = usePulseBinding(0.75)

	local animationSpeed = if props.animationSpeed ~= nil then math.max(props.animationSpeed, 0) else 0.75

	local gradientOffset =
		if props.gradientOffset ~= nil and props.gradientOffset > 0 then props.gradientOffset else 1.05

	local default = tokens.Color.Content.Default
	local textStyle = props.textStyle or default
	local color3 = textStyle.Color3 or default.Color3
	local transparency = textStyle.Transparency or default.Transparency

	local color = React.useMemo(function()
		return generateShimmerGradient(color3)
	end, { color3 })

	if props.isShimmerEnabled == false then
		return {
			children = props.children,
			textStyle = props.textStyle,
		}
	end

	if preferences.reducedMotion then
		return {
			children = props.children,
			textStyle = pulseBinding:map(function(value: number)
				return {
					Color3 = color3,
					Transparency = math.min(transparency + value * 0.1, 1),
				}
			end),
		}
	end

	return {
		children = {
			Content = React.createElement(React.Fragment, nil, props.children),
			ShimmerGradient = React.createElement("UIGradient", {
				Color = color,
				Offset = clock:map(function(value: number)
					return Vector2.new(value * animationSpeed % gradientOffset - gradientOffset / 2, 0)
				end),
				Rotation = 15,
			}),
		},
		textStyle = {
			Color3 = white,
			Transparency = transparency,
		},
	}
end

return useShimmerText