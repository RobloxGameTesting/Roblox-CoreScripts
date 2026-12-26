local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)

local MobileGameJoinCard = require(GameJoinCard.Components.MobileGameJoinCard.MobileGameJoinCard)
local useInExperienceGameJoinCardViewModel = require(script.Parent.useInExperienceGameJoinCardViewModel)
local Types = require(script.Parent.Types)

local function InExperienceGameJoinCard(p)
	local inExperienceGameJoinCardViewModel = useInExperienceGameJoinCardViewModel(p)
	return React.createElement(MobileGameJoinCard, inExperienceGameJoinCardViewModel)
end

return InExperienceGameJoinCard