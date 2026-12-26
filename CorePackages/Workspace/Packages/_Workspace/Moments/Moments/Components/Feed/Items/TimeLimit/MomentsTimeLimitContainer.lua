local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local MomentsTimeLimitView = require(script.Parent.MomentsTimeLimitView)
local useMomentsTimeLimitViewModel = require(script.Parent.useMomentsTimeLimitViewModel)

local function MomentsTimeLimitContainer()
	local momentsTimeLimitViewModel = useMomentsTimeLimitViewModel()
	return React.createElement(MomentsTimeLimitView, momentsTimeLimitViewModel)
end

return MomentsTimeLimitContainer