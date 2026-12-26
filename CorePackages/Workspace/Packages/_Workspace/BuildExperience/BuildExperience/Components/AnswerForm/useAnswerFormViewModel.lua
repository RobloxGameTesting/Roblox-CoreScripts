local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local AnswerFormView = require(script.Parent.AnswerFormView)
local FFlagBuildExperienceAnswerFormStableInput = require(BuildExperience.Flags.FFlagBuildExperienceAnswerFormStableInput)

local function useStableCustomText(current, signalState: string?)
	local binding, setBinding = React.useBinding(current and current.getText() or "")
	React.useEffect(function()
		local text = current and current.getText() or ""
		if binding:getValue() ~= text then
			setBinding(text)
		end
	end, { current })

	React.useEffect(function()
		if signalState == nil and (current == nil or current.getText() == nil) and binding:getValue() ~= "" then
			setBinding("")
		end
	end, { signalState, current })

	local ref = React.useRef(current)
	ref.current = current

	local setText = React.useCallback(function(text: string?)
		setBinding(text or "")
		if ref.current then
			ref.current.setText(text)
		end
	end, {})

	local onChanged = React.useCallback(function(p: string)
		if p ~= binding:getValue() then
			setText(p)
		end
	end, {})

	return { binding = binding, setText = setText, onChanged = onChanged }
end

local function useAnswerFormViewModel(props)
	local state = props.state
	local draft = if state then state.draft else nil
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return if draft then draft.getText(p) else nil
		end)
	end, { draft })
	local signalState = SignalsReact.useSignalState(computed)

	local stableCustomText
	if FFlagBuildExperienceAnswerFormStableInput then
		stableCustomText = useStableCustomText(draft, signalState)
	end

	local tokens = Foundation.Hooks.useTokens()
	local localization = useLocalization({
		customOption = LocalizationStrings.ANSWER_FORM_CUSTOM_OPTION,
		progress = {
			"CommonUI.Controls.Label.PageCount",
			["current:int"] = if state then state.questionIndex else 0,
			["total:int"] = if state then state.questionCount else 0,
		},
	})
	if state == nil then
		return nil
	end
	assert(
		props.actions ~= nil and props.onSubmitText ~= nil and props.onStop ~= nil,
		"Active answer form requires actions"
	)

	local actions = props.actions
	local setText = if stableCustomText then stableCustomText.setText else state.draft.setText
	local onSubmitText = props.onSubmitText
	local isReadOnly = props.isReadOnly == true
	local question = state.question
	local flag = question.responseType == "multi_select"
	local isCustom = #question.options == 0 or signalState ~= nil
	local customText = signalState or ""
	local selectedOptionId = state.selectedOptionId
	local options = {}
	for _, option in question.options do
		table.insert(options, {
			id = option.id,
			title = option.title,
			description = option.description,
			isSelected = not isCustom
				and (if typeof(selectedOptionId) == "table" then table.find(selectedOptionId, option.id) ~= nil else selectedOptionId == option.id),
			onActivated = function()
				if state.isSubmitting or isReadOnly then
					return
				end
				setText(nil)
				local fn = actions.onAnswerSelectedByToolCallId[state.toolCallId]
				if fn ~= nil then
					if isCustom then
						fn(question, option, true)
					else
						fn(question, option)
					end
				end
			end,
		})
	end
	local kind = string.match(customText, "^%s*(.-)%s*$") or ""
	local v = if typeof(selectedOptionId) == "table" then #selectedOptionId > 0 else selectedOptionId ~= nil

	local flag2 = actions.onAnswerBackByToolCallId[state.toolCallId] ~= nil
	local isSubmitting = state.isSubmitting or isReadOnly or (if isCustom then kind == "" else not v)

	return {
		LayoutOrder = props.LayoutOrder,
		title = question.question,
		options = options,
		isMultiSelect = flag,
		isSubmitting = state.isSubmitting,
		isReadOnly = isReadOnly,
		isCustom = isCustom,
		customText = customText,
		customTextBinding = if stableCustomText then stableCustomText.binding else nil,
		customLabel = localization.customOption,
		progressText = localization.progress,
		errorText = props.errorText,

		showForward = flag or isCustom or flag2 and v and not state.isSubmitting,
		isForwardDisabled = isSubmitting,
		showBack = flag2 and state.questionIndex > 1,
		isBackDisabled = state.isSubmitting or isReadOnly,
		footerInset = tokens.Padding.Small,
		onCustomActivated = function()
			if not state.isSubmitting and not isReadOnly then
				setText("")
			end
		end,
		onCustomChanged = if stableCustomText
			then stableCustomText.onChanged
			else function(text: string)
				state.draft.setText(text)
			end,
		onForward = function()
			if isSubmitting then
				return
			end
			if isCustom then
				onSubmitText(state.toolCallId, question.id, kind)
			else
				local fn = actions.onAnswerConfirmedByToolCallId[state.toolCallId]
				if fn ~= nil then
					fn()
				end
			end
		end,
		onBack = function()
			if state.isSubmitting or isReadOnly then
				return
			end
			local fn = actions.onAnswerBackByToolCallId[state.toolCallId]
			if fn ~= nil then
				if signalState ~= nil and kind == "" then
					setText(nil)
				end
				fn()
			end
		end,
		onStop = props.onStop,
	}
end

return useAnswerFormViewModel