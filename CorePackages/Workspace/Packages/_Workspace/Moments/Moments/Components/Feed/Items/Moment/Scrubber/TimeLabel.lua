local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useMomentProgress = require(script.Parent.Parent.Hooks.useMomentProgress)
local getColorStyleWithTransparency = require(Moments.Utils.getColorStyleWithTransparency)

local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local function formatTime(duration: number): string -- 1 equivalent call inferred from this helper
	duration = math.max(0, duration)
	local minutes = math.floor(duration / 60)
	local seconds = math.floor(duration % 60)
	return string.format("%d:%02d", minutes, seconds)
end

local function TimeLabel(props)
	local tokens = useTokens()

	local text = props.progress:map(function(value)
		return string.format("%s / %s", formatTime(value.time), formatTime(value.duration)) -- inferred equivalent call
	end)

	local textStyle = props.animationRatio:map(function(value: number)
		return getColorStyleWithTransparency(tokens.Color.Content.Emphasis, 1 - value)
	end)

	return React.createElement(Text, {
		tag = "auto-xy text-label-medium content-emphasis",
		Text = text,
		textStyle = textStyle,
		LayoutOrder = props.LayoutOrder,
	})
end

return React.memo(TimeLabel)