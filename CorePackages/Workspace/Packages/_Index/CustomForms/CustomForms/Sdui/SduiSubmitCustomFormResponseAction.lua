local CustomForms = script:FindFirstAncestor("CustomForms")
local parent = CustomForms.Parent

local Promise = require(parent.Promise)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local customFormEntry = require(CustomForms.Sdui.customFormEntry)
local getSduiCustomFormVerticalRegistry = require(CustomForms.Sdui.getSduiCustomFormVerticalRegistry)

local function isId(value): boolean -- 6 equivalent calls inferred from this helper
	return type(value) == "string" and value ~= ""
end

local function readAnswers(response)
	if type(response) ~= "table" or type(response.answers) ~= "table" then
		return nil
	end
	local result = {}
	for _, answer in response.answers do
		if type(answer) ~= "table" or not isId(answer.fieldId) or type(answer.optionIds) ~= "table" then -- inferred equivalent call
			return nil
		end
		if answer.fieldType ~= "Radio" and answer.fieldType ~= "Checkbox" then
			return nil
		end
		local optionIds = {}
		for _, optionId in answer.optionIds do
			if not isId(optionId) then -- inferred equivalent call
				return nil
			end

			table.insert(optionIds, optionId)
		end
		table.insert(result, { fieldId = answer.fieldId, fieldType = answer.fieldType, optionIds = optionIds })
	end
	return result
end

local function reportInvalid(data, message: string)
	data.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
		name = SduiActionType.SubmitCustomFormResponse,
		message = message,
	}, data.appPage)
	return Promise.reject(message)
end

local function SduiSubmitCustomFormResponseAction(p, _, data)
	local actionParams = if p and p.actionParams then p.actionParams else {}
	local answers = readAnswers(actionParams.response)
	local configKey = data.configKey
	if
		not (
			isId(actionParams.entityId) -- inferred equivalent call
			and isId(actionParams.formId) -- inferred equivalent call
			and isId(actionParams.cfVertical) -- inferred equivalent call
			and answers
			and isId(configKey) -- inferred equivalent call
		)
	then
		return reportInvalid(data, "Missing entityId, formId, cfVertical, response answers, or configKey")
	end

	assert(answers and configKey, "checked above")

	local vertical = getSduiCustomFormVerticalRegistry().getVertical(actionParams.cfVertical)
	if not vertical then
		return reportInvalid(data, `No CustomForm adapter for cfVertical: {actionParams.cfVertical}`)
	end

	local v = {
		entityId = actionParams.entityId,
		formId = actionParams.formId,
		cfVertical = actionParams.cfVertical,
		answers = answers,
		current = customFormEntry.findForm(configKey, actionParams.formId),
	}
	local fetchResults = vertical.fetchResults

	return Promise.try(vertical.submit, v)
		:catch(function(message)
			data.dependencies.logger.reportError(SduiErrorType.FailedToExecuteAction, {
				name = SduiActionType.SubmitCustomFormResponse,
				message = tostring(message),
			}, data.appPage)

			return Promise.reject(message)
		end)
		:andThen(function()
			if not fetchResults then
				return nil
			end

			return Promise.try(fetchResults, v):catch(function(err)
				data.dependencies.logger.reportError(SduiErrorType.FailedToExecuteAction, {
					name = SduiActionType.SubmitCustomFormResponse,
					message = `Results after submit failed: {tostring(err)}`,
				}, data.appPage)
				return nil
			end)
		end)
		:andThen(function(p)
			if p ~= nil and not customFormEntry.isFormData(p, v.formId) then
				data.dependencies.logger.reportError(SduiErrorType.FailedToUpdateDataStores, {
					name = SduiActionType.SubmitCustomFormResponse,
					message = `Fresh data for form {v.formId} is for another form`,
				}, data.appPage)
				p = nil
			end
			local result = customFormEntry.updateForm(configKey, v.formId, function(p2)
				if p ~= nil then
					return p
				end

				local answers2 = {}
				for _, answer in answers do
					table.insert(answers2, { field_id = answer.fieldId, option_ids = answer.optionIds })
				end
				local clone = table.clone(p2)
				clone.viewer_response = { answers = answers2 }
				clone.results = nil
				return clone
			end)

			if not result then
				data.dependencies.logger.reportError(SduiErrorType.FailedToUpdateDataStores, {
					name = SduiActionType.SubmitCustomFormResponse,
					message = `No form {v.formId} under {configKey} to show the response`,
				}, data.appPage)
			end
		end)
end

return SduiSubmitCustomFormResponseAction