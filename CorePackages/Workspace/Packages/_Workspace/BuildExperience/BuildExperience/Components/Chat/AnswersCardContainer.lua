local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local React = require(parent.React)

local AnswersCardView = require(script.Parent.AnswersCardView)
local useAnswersCardViewModel = require(script.Parent.useAnswersCardViewModel)

local function AnswersCardContainer(p)
	local answersCardViewModel = useAnswersCardViewModel(p)
	return React.createElement(AnswersCardView, answersCardViewModel)
end

return AnswersCardContainer