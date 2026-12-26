local field_types = {
	Radio = "CUSTOM_FORM_FIELD_TYPE_RADIO",
	Checkbox = "CUSTOM_FORM_FIELD_TYPE_CHECKBOX",
}

local function list(path) -- 6 equivalent calls inferred from this helper
	return if type(path) == "table" then path else {}
end

local function toDefinition(form_id: string, form)
	local sections = {}
	local result = {}
	local formSpecs = if type(form) == "table" then form.formSpecs else nil
	for _, v in list(if type(formSpecs) == "table" then formSpecs.sections else nil) do -- inferred equivalent call
		local fields = {}
		for _, v2 in list(v.fieldSpecs) do -- inferred equivalent call
			local options = {}
			for _, v3 in list(v2.options) do -- inferred equivalent call
				table.insert(options, { option_id = v3.optionId, label = v3.label })
			end
			local v3 = {
				field_id = v2.fieldId,
				field_type = field_types[v2.type],
				label = v2.label,
				options = options,
			}
			table.insert(fields, v3)
			table.insert(result, v3)
		end
		table.insert(sections, { id = v.id, header = v.header, fields = fields })
	end
	return {
		form_id = form_id,
		title = if type(form) == "table" then form.title else nil,
		description = if type(form) == "table" then form.description else nil,
		sections = sections,
	}, result
end

local function toResults(results)
	if type(results) ~= "table" then
		return nil
	end
	local field_results = {}
	for _, v in list(results.fieldResults) do -- inferred equivalent call
		local option_results = {}
		for _, v2 in list(v.optionResults) do -- inferred equivalent call
			table.insert(option_results, {
				option_id = v2.optionId,
				vote_count = v2.voteCount,
				percentage = v2.percentage,
			})
		end
		table.insert(field_results, { field_id = v.fieldId, option_results = option_results })
	end
	return { total_responses = results.totalResponses, field_results = field_results }
end

local function toViewerResponse(userResponse, items)
	local values = if type(userResponse) == "table" then userResponse.values else nil
	if type(values) ~= "table" then
		return nil
	end
	local answers = {}
	for _, item in items do
		local value = values[item.field_id]
		if type(value) == "table" then
			local set = {}
			if type(value.choiceOptionId) == "string" then
				set[value.choiceOptionId] = true
			end
			for _, key in list(value.multiChoiceOptionIds) do -- inferred equivalent call
				set[key] = true
			end
			local option_ids = {}
			for _, option in item.options do
				if set[option.option_id] then
					table.insert(option_ids, option.option_id)
				end
			end
			if #option_ids > 0 then
				table.insert(answers, { field_id = item.field_id, option_ids = option_ids })
			end
		end
	end
	return { answers = answers }
end

local function toCustomFormData(form_id: string, data, p)
	local form = if type(data) == "table" then data.form else nil
	local form_definition, result = toDefinition(form_id, form)
	return {
		form_definition = form_definition,
		viewer_response = toViewerResponse(if type(data) == "table" then data.userResponse else nil, result),
		results = toResults(if type(data) == "table" then data.results else nil),
		is_editable = if p then p.is_editable else nil,
		disabled_message = if p then p.disabled_message else nil,
	}
end

return toCustomFormData