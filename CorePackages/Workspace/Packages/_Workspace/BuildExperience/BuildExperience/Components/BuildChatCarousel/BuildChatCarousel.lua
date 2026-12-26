local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local BuildChatCarouselTypes = require(script.Parent.BuildChatCarouselTypes)
local BuildChatCarouselView = require(script.Parent.BuildChatCarouselView)
local useBuildChatCarouselViewModel = require(script.Parent.useBuildChatCarouselViewModel)

local function BuildChatCarousel(p)
	local buildChatCarouselViewModel = useBuildChatCarouselViewModel(p)
	return React.createElement(BuildChatCarouselView, buildChatCarouselViewModel)
end

return BuildChatCarousel