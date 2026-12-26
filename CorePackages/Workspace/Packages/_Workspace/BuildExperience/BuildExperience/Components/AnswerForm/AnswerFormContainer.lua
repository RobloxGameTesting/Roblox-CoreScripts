local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local React = require(parent.React)

local AnswerFormView = require(script.Parent.AnswerFormView)
local useAnswerFormViewModel = require(script.Parent.useAnswerFormViewModel)

local function AnswerFormContainer(p)
	local answerFormViewModel = useAnswerFormViewModel(p)
	if answerFormViewModel == nil then
		return nil
	end

	return React.createElement(AnswerFormView, answerFormViewModel)
end

return AnswerFormContainer