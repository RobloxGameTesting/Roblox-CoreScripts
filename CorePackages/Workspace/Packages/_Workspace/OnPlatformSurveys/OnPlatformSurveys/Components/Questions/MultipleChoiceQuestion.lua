local OnPlatformSurveys = script:FindFirstAncestor("OnPlatformSurveys")
local parent = OnPlatformSurveys.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local List = Foundation.List
local ListItemInputType = Foundation.Enums.ListItemInputType
local TextInput = Foundation.TextInput
local View = Foundation.View

local FFlagInlineSurveyChoiceTextEntry = require(parent.SharedFlags).FFlagInlineSurveyChoiceTextEntry

local inlineSurveyHelpers = require(OnPlatformSurveys.Utils.inlineSurveyHelpers)
local InlineQuestionType = require(OnPlatformSurveys.Enums.InlineQuestionType)
local InlineSurveyTypes = require(OnPlatformSurveys.Types.InlineSurveyTypes)

local v = {}
local v2 = {}

local function MultipleChoiceQuestion(props)
	local question = props.question
	local answer = props.answer
	local onAnswerChanged = props.onAnswerChanged
	local isDisabled = props.isDisabled == true
	local isMultipleChoiceMulti = question.type == InlineQuestionType.MultipleChoiceMulti
	local choices = question.choices or v2

	local choiceIdSet = React.useMemo(function()
		local choiceIdSet = {}
		for _, choiceId in answer.choiceIds or v do
			choiceIdSet[choiceId] = true
		end
		return choiceIdSet
	end, { answer })

	local ref = React.useRef(answer)
	ref.current = answer

	local children = React.useMemo(function()
		local children = {}
		for i, choice in choices do
			local id = choice.id

			children[string.format("Choice_%d_%s", i, id)] = React.createElement(List.Item, {
				title = choice.label,

				LayoutOrder = if FFlagInlineSurveyChoiceTextEntry then i * 2 else i,
				onActivated = {
					onActivated = function()
						if isDisabled then
							return
						end
						onAnswerChanged({
							choiceIds = inlineSurveyHelpers.toggleChoice(answer, id, isMultipleChoiceMulti),
							choiceTexts = if FFlagInlineSurveyChoiceTextEntry then answer.choiceTexts else nil,
						})
					end,
					inputType = if isMultipleChoiceMulti then ListItemInputType.Checkbox else ListItemInputType.Radio,
					isChecked = choiceIdSet[id] == true,
				},
			})

			if FFlagInlineSurveyChoiceTextEntry and choice.requiresText == true then
				children[string.format("ChoiceText_%d_%s", i, id)] = React.createElement(TextInput, {
					text = answer.choiceTexts ~= nil and answer.choiceTexts[id] or "",
					label = "",

					width = UDim.new(1, 0),
					isDisabled = isDisabled,
					LayoutOrder = i * 2 + 1,
					onChanged = function(p: string)
						if isDisabled then
							return
						end
						local current = ref.current
						local clone = if current.choiceTexts ~= nil then table.clone(current.choiceTexts) else {}
						clone[id] = p
						onAnswerChanged({
							choiceIds = current.choiceIds,
							choiceTexts = clone,
						})
					end,
				})
			end
		end
		return children
	end, { choices, answer, choiceIdSet, isMultipleChoiceMulti, isDisabled, onAnswerChanged })

	return React.createElement(View, {
		tag = "col gap-small size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
	}, {
		Choices = React.createElement(
			List.Root,
			{
				LayoutOrder = 1,

				hasDivider = {
					hasDivider = true,
					isInset = false,
				},
				isContained = { isContained = false, hasMargin = false },
			},
			children
		),
	})
end

return React.memo(MultipleChoiceQuestion)