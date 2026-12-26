local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local useTokens = Foundation.Hooks.useTokens

local function SquadLobbyRatingIcon(props)
	local tokens = useTokens()
	local v = 52 * tokens.Config.UI.Scale

	return React.createElement(Foundation.Image, {
		Image = props.image,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(math.round(v * props.aspectRatio), math.round(v)),
		testId = props.testId,
	})
end

return SquadLobbyRatingIcon