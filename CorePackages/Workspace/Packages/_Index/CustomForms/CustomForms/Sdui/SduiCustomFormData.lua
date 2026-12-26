local CustomForms = script:FindFirstAncestor("CustomForms")
local CustomFormSelection = require(CustomForms.Form.CustomFormSelection)

local function isId(id): boolean -- 8 equivalent calls inferred from this helper
	return type(id) == "string" and #id > 0
end

local function isOptionalText(value): boolean -- 4 equivalent calls inferred from this helper
	return value == nil or type(value) == "string"
end

local function isArray(list): boolean
	if type(list) ~= "table" then
		return false
	end
	local count = 0
	for i in list do
		if type(i) ~= "number" or i < 1 or i % 1 ~= 0 then
			return false
		end
		count += 1
	end
	for i = 1, count do
		if list[i] == nil then
			return false
		end
	end
	return true
end

local function listOrEmpty(p) -- 4 equivalent calls inferred from this helper
	return if p == nil then {} else p
end

local function fieldType(fieldType2): string? -- 1 equivalent call inferred from this helper
	if fieldType2 == 1 or fieldType2 == "CUSTOM_FORM_FIELD_TYPE_RADIO" then
		return "Radio"
	elseif fieldType2 == 2 or fieldType2 == "CUSTOM_FORM_FIELD_TYPE_CHECKBOX" then
		return "Checkbox"
	end
	return nil
end

local function readDefinition(data)
	if type(data) ~= "table" or not isId(data.formId) or not isArray(data.sections) then -- inferred equivalent call
		return nil
	end
	if not isOptionalText(data.title) or not isOptionalText(data.description) then -- inferred equivalent call
		return nil
	end
	local sections = {}
	local idSet = {}
	local fieldIdSet = {}
	local count = 0
	for _, section in data.sections do
		if type(section) ~= "table" or not isId(section.id) or idSet[section.id] then -- inferred equivalent call
			return nil
		end
		if not isOptionalText(section.header) or not isArray(section.fields) then -- inferred equivalent call
			return nil
		end
		idSet[section.id] = true
		local fields = {}
		for _, field in section.fields do
			if type(field) ~= "table" or not isId(field.fieldId) or fieldIdSet[field.fieldId] then -- inferred equivalent call
				return nil
			end
			local fieldType2 = fieldType(field.fieldType) -- inferred equivalent call
			if not fieldType2 then
				return nil, true
			end
			if not isOptionalText(field.label) or not isArray(field.options) or #field.options == 0 then -- inferred equivalent call
				return nil
			end
			fieldIdSet[field.fieldId] = true
			count += 1
			local options = {}
			local optionIdSet = {}
			for _, option in field.options do
				if type(option) ~= "table" or not isId(option.optionId) or optionIdSet[option.optionId] then -- inferred equivalent call
					return nil
				end
				if type(option.label) ~= "string" then
					return nil
				end
				optionIdSet[option.optionId] = true
				table.insert(options, { optionId = option.optionId, label = option.label })
			end
			local field2 = { fieldId = field.fieldId, fieldType = fieldType2, label = field.label, options = options }
			table.insert(fields, field2)
		end
		table.insert(sections, { id = section.id, header = section.header, fields = fields })
	end
	if count == 0 then
		return nil
	end
	return { formId = data.formId, title = data.title, description = data.description, sections = sections }
end

local function indexFields(p)
	local fieldsByFieldId = {}
	for _, section in p.sections do
		for _, field in section.fields do
			fieldsByFieldId[field.fieldId] = field
		end
	end
	return fieldsByFieldId
end

local function hasOption(p, optionId: string): boolean -- 2 equivalent calls inferred from this helper
	for _, option in p.options do
		if option.optionId == optionId then
			return true
		end
	end
	return false
end

local function readResponse(p, p2)
	if type(p) ~= "table" then
		return nil
	end
	local list = listOrEmpty(p.answers) -- inferred equivalent call
	if not isArray(list) then
		return nil
	end
	local fieldsByFieldId = indexFields(p2)
	local setsByFieldId = {}
	for _, item in list do
		if type(item) ~= "table" or not isId(item.fieldId) or setsByFieldId[item.fieldId] then -- inferred equivalent call
			return nil
		end
		local field = fieldsByFieldId[item.fieldId]
		if not field or not isArray(item.optionIds) or #item.optionIds == 0 then
			return nil
		end
		if field.fieldType == "Radio" and #item.optionIds ~= 1 then
			return nil
		end
		local optionIdSet = {}
		for _, optionId in item.optionIds do
			if not isId(optionId) or not hasOption(field, optionId) or optionIdSet[optionId] then -- inferred equivalent call
				return nil
			end
			optionIdSet[optionId] = true
		end
		setsByFieldId[item.fieldId] = optionIdSet
	end
	return setsByFieldId
end

local function readCount(value)
	if type(value) == "number" then
		if value < 0 or value > 9007199254740991 or value % 1 ~= 0 then
			return nil
		end
		return string.format("%.0f", value)
	elseif type(value) == "string" and string.match(value, "^%d+$") then
		local text = string.gsub(value, "^0+", "")
		if text == "" then text = "0" end
		if #text < 19 or #text == 19 and text <= "9223372036854775807" then
			return text
		end
	end
	return nil
end

local function readResults(p, p2)
	if type(p) ~= "table" then
		return nil
	end
	local list = listOrEmpty(p.fieldResults) -- inferred equivalent call
	if not isArray(list) then
		return nil
	end
	local totalResponses = readCount(if p.totalResponses == nil then 0 else p.totalResponses)
	if not totalResponses then
		return nil
	end
	local fieldsByFieldId = indexFields(p2)
	local v = { totalResponses = totalResponses, fields = {} }
	for _, item in list do
		if type(item) ~= "table" or not isId(item.fieldId) then -- inferred equivalent call
			return nil
		end
		local field = fieldsByFieldId[item.fieldId]
		local list2 = listOrEmpty(item.optionResults) -- inferred equivalent call
		if not field or v.fields[item.fieldId] or not isArray(list2) then
			return nil
		end
		local fields = {}
		for _, item2 in list2 do
			if type(item2) ~= "table" or not isId(item2.optionId) or not hasOption(field, item2.optionId) then -- inferred equivalent call
				return nil
			end
			local voteCount = readCount(if item2.voteCount == nil then 0 else item2.voteCount)
			local percentage = if item2.percentage == nil then 0 else item2.percentage
			if not voteCount or fields[item2.optionId] or type(percentage) ~= "number" then
				return nil
			end
			if percentage < 0 or percentage > 100 or percentage % 1 ~= 0 then
				return nil
			end
			fields[item2.optionId] = { voteCount = voteCount, percentage = percentage }
		end
		for _, option in field.options do
			if not fields[option.optionId] then
				fields[option.optionId] = { voteCount = "0", percentage = 0 }
			end
		end
		v.fields[item.fieldId] = fields
	end
	return v
end

local function readErrors(p, p2, p3: string)
	local errors = { fields = {}, form = {} }
	if p == nil then
		return errors
	end
	local list = if type(p) == "table" then listOrEmpty(p.errors) else nil -- inferred equivalent call
	if not isArray(list) then
		table.insert(errors.form, p3)
		return errors
	end
	local fieldsByFieldId = indexFields(p2)
	for _, item in list do
		local v
		if type(item) == "table" and type(item.message) == "string" and item.message ~= "" then
			v = item.message
		else
			v = p3
		end

		local fieldId = if type(item) == "table" then item.fieldId else nil
		if type(fieldId) == "string" and fieldsByFieldId[fieldId] then
			local field = errors.fields[fieldId] or {}
			table.insert(field, v)
			errors.fields[fieldId] = field
		else
			table.insert(errors.form, v)
		end
	end
	return errors
end

return {
	readDefinition = readDefinition,
	readResponse = readResponse,
	readResults = readResults,
	readErrors = readErrors,
}