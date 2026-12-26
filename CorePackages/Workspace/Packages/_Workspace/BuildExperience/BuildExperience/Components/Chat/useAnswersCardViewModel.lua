local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local React = require(parent.React)
local Localization = require(parent.Localization)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local AnswersCardView = require(script.Parent.AnswersCardView)

local useLocalization = Localization.Hooks.useLocalization

local function useAnswersCardViewModel(p)
	local localization = useLocalization({ answers = LocalizationStrings.ANSWER_FORM_ANSWERS })
	local state, setState = React.useBinding(0)
	local onContentSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end, {})
	local rows = {}

	for _, prompt in p.prompts do
		local answers = {}
		if prompt.customResponseText ~= nil then
			table.insert(answers, { title = prompt.customResponseText })
		else
			local selectedOptionId = prompt.selectedOptionId
			for _, option in prompt.question.options do
				local v
				if typeof(selectedOptionId) == "table" then
					v = table.find(selectedOptionId, option.id) ~= nil
				else
					v = selectedOptionId == option.id
				end
				if v then
					table.insert(answers, {
						title = option.title,
						description = if option.description ~= "" then option.description else nil,
					})
				end
			end
		end
		table.insert(rows, {
			question = prompt.question.question,
			answers = answers,
		})
	end

	return {
		LayoutOrder = p.LayoutOrder,
		Size = state:map(function(yOffset: number)
			return UDim2.new(1, 0, 0, yOffset)
		end),
		headerText = localization.answers,
		rows = rows,
		onContentSizeChanged = onContentSizeChanged,
	}
end

return useAnswersCardViewModel