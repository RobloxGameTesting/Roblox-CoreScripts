local function selectOption(byFieldId, p, key: string)
	local clone = table.clone(byFieldId)
	local clone2 = if p.fieldType == "Radio" then {} else table.clone(byFieldId[p.fieldId] or {})
	clone2[key] = p.fieldType == "Radio" or not clone2[key]
	clone[p.fieldId] = clone2
	return clone
end

local function buildResponse(p, byFieldId)
	local answers = {}
	local fieldIds = {}
	for _, section in p.sections do
		for _, field in section.fields do
			local optionIds = {}
			for _, option in field.options do
				if (byFieldId[field.fieldId] or {})[option.optionId] then
					table.insert(optionIds, option.optionId)
				end
			end
			if #optionIds == 0 or field.fieldType == "Radio" and #optionIds ~= 1 then
				table.insert(fieldIds, field.fieldId)
			end
			table.insert(answers, { fieldId = field.fieldId, optionIds = optionIds })
		end
	end
	return if #fieldIds == 0 then { answers = answers } else nil, fieldIds
end

local function draftKey(p): string
	local texts = {}
	local function append(p: string) -- 8 equivalent calls inferred from this helper
		table.insert(texts, `{#p}:{p}`)
	end
	append(p.formId) -- inferred equivalent call
	append(tostring(#p.sections)) -- inferred equivalent call
	for _, section in p.sections do
		append(section.id) -- inferred equivalent call
		append(tostring(#section.fields)) -- inferred equivalent call
		for _, field in section.fields do
			append(field.fieldId) -- inferred equivalent call
			append(field.fieldType) -- inferred equivalent call
			append(tostring(#field.options)) -- inferred equivalent call
			for _, option in field.options do
				append(option.optionId) -- inferred equivalent call
			end
		end
	end
	return table.concat(texts, ":")
end

return {
	selectOption = selectOption,
	buildResponse = buildResponse,
	draftKey = draftKey,
}