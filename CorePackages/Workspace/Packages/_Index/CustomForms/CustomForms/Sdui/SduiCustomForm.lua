local CustomForms = script:FindFirstAncestor("CustomForms")
local parent = CustomForms.Parent
local Players = game:GetService("Players")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local CustomFormContainer = require(CustomForms.Form.CustomFormContainer)
local CustomFormSelection = require(CustomForms.Form.CustomFormSelection)
local SduiCustomFormData = require(script.Parent.SduiCustomFormData)
local getSduiCustomFormVerticalRegistry = require(script.Parent.getSduiCustomFormVerticalRegistry)

local function getViewerUserId() -- 1 equivalent call inferred from this helper
	local localPlayer = Players.LocalPlayer
	local userId = if localPlayer then localPlayer.UserId else nil
	return if userId and userId > 0 then userId else nil
end

local function useResultsRefresh(draftKey: string?, current, duration, current2)
	local ref = React.useRef(current)
	ref.current = current
	local ref2 = React.useRef(current2)
	ref2.current = current2
	local isFunction = type(current) == "function"
	React.useEffect(function()
		if draftKey == nil or not isFunction or type(duration) ~= "number" or duration <= 0 then
			return nil
		end
		local flag = true
		local thread

		local done = false
		local function reportFailure(message)
			local current = ref2.current
			if done or not current then
				return
			end
			done = true
			current.dependencies.logger.reportError(SduiCoreSystem.SduiErrors.SduiErrorType.FailedToExecuteAction, {
				componentType = SduiCoreSystem.SduiComponentType.CustomForm,
				propName = "onRefreshResults",
				message = tostring(message),
			}, current.appPage)
		end
		local function schedule() -- 1 equivalent call inferred from this helper
			thread = task.delay(duration, function()
				thread = nil
				if not flag then
					return
				end
				local success, result = pcall(ref.current, nil, nil, nil)
				if success and type(result) == "table" and type(result.andThen) == "function" then
					result:andThen(function()
						if flag then
							schedule()
						end
					end, function(message)
						if flag then
							reportFailure(message)
							schedule()
						end
					end)
				else
					if not success then
						reportFailure(result)
					end
					schedule()
				end
			end)
		end
		schedule() -- inferred equivalent call
		return function()
			flag = false
			if thread then
				task.cancel(thread)
			end
		end
	end, { draftKey, isFunction, duration })
end

local function errorText(props)
	local submissionErrorMessage = props.submissionErrorMessage
	if submissionErrorMessage and submissionErrorMessage ~= "" then
		return (React.createElement(Foundation.Text, {
			Text = submissionErrorMessage,
			LayoutOrder = props.layoutOrder or 0,
			testId = `{props.testId or "--sdui-custom-form"}--error`,
			tag = "size-full-0 auto-y text-body-medium text-align-x-left content-alert",
		}))
	end
	return nil
end

local function SduiCustomForm(props)
	local definition, v = SduiCustomFormData.readDefinition(props.formDefinition)
	local hasViewerResponse = props.viewerResponse ~= nil
	useResultsRefresh(
		if definition and hasViewerResponse then CustomFormSelection.draftKey(definition) else nil,
		props.onRefreshResults,
		props.resultsRefreshIntervalSeconds,
		props.sduiContext
	)

	if props.formDefinition == nil or v then
		return nil
	elseif not definition then
		return errorText(props)
	end

	local response
	if hasViewerResponse then
		response = SduiCustomFormData.readResponse(props.viewerResponse, definition)
	end
	local results = if props.results ~= nil then SduiCustomFormData.readResults(props.results, definition) else nil
	local hasInvalidData = hasViewerResponse and response == nil or props.results ~= nil and results == nil

	local onSubmit = props.onSubmit
	local sduiContext = props.sduiContext
	local onSubmit2 = if type(onSubmit) == "function"
		then function(p, p2)
			local fieldTypesByFieldId = {}
			for _, section in definition.sections do
				for _, field in section.fields do
					fieldTypesByFieldId[field.fieldId] = field.fieldType
				end
			end
			local answers = {}
			for _, answer in p.answers do
				table.insert(answers, {
					fieldId = answer.fieldId,
					fieldType = fieldTypesByFieldId[answer.fieldId],
					optionIds = answer.optionIds,
				})
			end
			local success, result = pcall(onSubmit, nil, p2, { response = { answers = answers } })
			if not success then
				if sduiContext then
					sduiContext.dependencies.logger.reportError(
						SduiCoreSystem.SduiErrors.SduiErrorType.FailedToExecuteAction,
						{
							componentType = SduiCoreSystem.SduiComponentType.CustomForm,
							propName = "onSubmit",
							message = "CustomForm submit callback failed",
						},
						sduiContext.appPage
					)
				end

				error(result, 0)
			end
			return result
		end
		else nil

	return React.createElement(CustomFormContainer, {
		definition = definition,
		response = if hasViewerResponse then response or {} else nil,
		results = results,
		hasInvalidData = hasInvalidData,
		isEditable = props.isDisabled == false,
		disabledMessage = props.disabledMessage,
		isSubmitting = props.isSubmitting,
		errors = SduiCustomFormData.readErrors(props.validationErrors, definition, props.submissionErrorMessage or ""),
		submitLabel = props.submitLabel,
		resultsSummary = props.resultsSummary,
		requiredErrorMessage = props.requiredErrorMessage,
		submissionErrorMessage = props.submissionErrorMessage,
		viewerUserId = getViewerUserId(), -- inferred equivalent call
		onSubmit = onSubmit2,
		layoutOrder = props.layoutOrder,
		testId = props.testId or "--sdui-custom-form",
	})
end

return React.memo(SduiCustomForm)