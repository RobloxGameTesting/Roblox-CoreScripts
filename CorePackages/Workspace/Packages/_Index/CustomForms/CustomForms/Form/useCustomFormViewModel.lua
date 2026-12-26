local CustomForms = script:FindFirstAncestor("CustomForms")
local parent = CustomForms.Parent
local React = require(parent.React)

local CustomFormView = require(script.Parent.CustomFormView)
local CustomFormSelection = require(script.Parent.CustomFormSelection)

local function isPromise(result): boolean -- 1 equivalent call inferred from this helper
	return type(result) == "table" and type(result.andThen) == "function"
end

local function useCustomFormViewModel(data)
	local definition = data.definition
	local state, setState = React.useState({})
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(false)

	local state4, setState4 = React.useState(false)
	local ref = React.useRef(0)
	React.useEffect(function()
		return function()
			ref.current += 1
		end
	end, {})
	local ref2 = React.useRef(nil)

	local state5, setState5 = React.useState(0)

	local response = data.response
	local flag = response ~= nil
	local hasInvalidData = data.hasInvalidData == true
	local isSubmitting = data.isSubmitting == true or state4
	local v = if response ~= nil then response else state
	local errors = data.errors or { fields = {}, form = {} }
	local onSubmit = data.onSubmit
	local isFunction = data.isEditable == true
		and not isSubmitting
		and not flag
		and not hasInvalidData
		and type(onSubmit) == "function"
	local response2, keys = CustomFormSelection.buildResponse(definition, v)
	local set = {}
	for _, key in keys do
		set[key] = true
	end
	local testId = data.testId or "--custom-form"

	local function change(field, p: string) -- 2 equivalent calls inferred from this helper
		if isFunction then
			setState(function(p2)
				return CustomFormSelection.selectOption(p2, field, p)
			end)
			setState3(false)
		end
	end

	local function submit()
		if not isFunction then
			return
		end
		setState2(true)
		if response2 and onSubmit then
			local success, result = pcall(onSubmit, response2, ref2.current)
			setState3(not success)
			if success and isPromise(result) then -- inferred equivalent call
				ref.current += 1
				local current = ref.current
				setState4(true)
				local function settle() -- 1 equivalent call inferred from this helper
					if ref.current == current then
						setState4(false)
					end
				end
				local promise = result:andThen(settle, function()
					settle() -- inferred equivalent call
					if ref.current == current then
						setState3(true)
					end
				end)

				if type(promise) == "table" and type(promise.finally) == "function" then
					promise:finally(settle)
				end
			end
		end
	end

	local results = data.results
	local sections = {}
	for _, section in definition.sections do
		local fields = {}
		for _, field in section.fields do
			local testId2 = `{testId}--field-{field.fieldId}`
			local v2 = v[field.fieldId] or {}
			local field2 = if results then results.fields[field.fieldId] else nil

			local showResults = flag and field2 ~= nil
			local flag2 = field.fieldType == "Radio" and not showResults and state5 > 0
			local options = {}
			local optionId = ""
			for _, option in field.options do
				local isChosen = v2[option.optionId] == true
				if isChosen then
					optionId = option.optionId
				end

				local v3
				if showResults and field2 then
					v3 = field2[option.optionId] or { voteCount = "0", percentage = 0 }
				end

				table.insert(options, {
					optionId = option.optionId,
					label = option.label,
					isChosen = isChosen,
					result = if v3 then { percentage = v3.percentage } else nil,
					onActivated = function()
						change(field, option.optionId) -- inferred equivalent call
					end,
					testId = `{testId2}--option-{option.optionId}`,
				})
			end
			table.insert(fields, {
				fieldId = field.fieldId,
				fieldType = field.fieldType,
				label = if field.label ~= definition.title then field.label else nil,
				options = options,
				showResults = showResults,
				rowWidth = if flag2 then state5 else nil,
				selectedRadio = optionId,
				onRadioChanged = function(p: string)
					change(field, p) -- inferred equivalent call
				end,
				errors = errors.fields[field.fieldId] or {},
				requiredMessage = if state2 and set[field.fieldId] and not flag then data.requiredErrorMessage else nil,

				testId = testId2,
			})
		end
		table.insert(sections, {
			id = section.id,
			header = section.header,
			fields = fields,
			testId = `{testId}--section-{section.id}`,
		})
	end

	local resultsSummary = data.resultsSummary
	return {
		title = definition.title,

		description = if definition.description ~= definition.title then definition.description else nil,
		sections = sections,
		isEditable = isFunction,
		isSubmitting = isSubmitting,
		summary = if flag and results and type(resultsSummary) == "string" and resultsSummary ~= ""
			then resultsSummary
			else nil,
		disabledMessage = if data.isEditable ~= true and not flag then data.disabledMessage else nil,
		formErrors = errors.form,
		failureMessage = if hasInvalidData or state3 then data.submissionErrorMessage else nil,
		submitLabel = if not flag then data.submitLabel else nil,
		submitRef = ref2,
		onSubmit = submit,
		onSectionsSizeChanged = function(guiObject)
			setState5(guiObject.AbsoluteSize.X)
		end,
		viewerUserId = data.viewerUserId,
		layoutOrder = data.layoutOrder,
		testId = testId,
	}
end

return useCustomFormViewModel