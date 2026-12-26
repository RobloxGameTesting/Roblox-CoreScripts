local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local getColorStyleWithTransparency = require(Moments.Utils.getColorStyleWithTransparency)
local MomentContext = require(script.Parent.MomentContext)

local useTokens = Foundation.Hooks.useTokens
local useSignalState = SignalsReact.useSignalState

local function VideoScrim(props)
	local tokens = useTokens()
	local moment = MomentContext.useMoment()
	local active = useSignalState(moment.store.getIsScrubbing)

	local backgroundTransparency = moment.animationRatio:map(function(value: number)
		return getColorStyleWithTransparency(tokens.Color.Common.Scrim, 1 - value).Transparency or 0
	end)

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = tokens.Color.Common.Scrim.Color3,
		BackgroundTransparency = backgroundTransparency,
		BorderSizePixel = 0,

		Active = active,
		ZIndex = props.ZIndex,
	})
end

return React.memo(VideoScrim)