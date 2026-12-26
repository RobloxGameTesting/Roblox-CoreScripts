local InExperienceCloudPlay = script:FindFirstAncestor("InExperienceCloudPlay")
local parent = InExperienceCloudPlay.Parent

local React = require(parent.React)
local RestyleTimerView = require(script.Parent.RestyleTimerView)
local useRestyleTimerViewModel = require(script.Parent.useRestyleTimerViewModel)

local function RestyleTimerContainer(p)
	local restyleTimerViewModel = useRestyleTimerViewModel(p)
	return if restyleTimerViewModel then React.createElement(RestyleTimerView, restyleTimerViewModel) else nil
end

return RestyleTimerContainer