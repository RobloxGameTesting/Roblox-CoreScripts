local CoreGui = game:GetService("CoreGui")

local parent = script.Parent
local parent2 = parent.Parent
local Roact = require(parent2.Roact)

local AdsEuDsaPromptHandler = require(script.Parent.AdsEuDsaPromptHandler)

local function starterScript()
	Roact.mount(Roact.createElement(AdsEuDsaPromptHandler), CoreGui, "AdsEuDsaPromptHandler")
end

return starterScript