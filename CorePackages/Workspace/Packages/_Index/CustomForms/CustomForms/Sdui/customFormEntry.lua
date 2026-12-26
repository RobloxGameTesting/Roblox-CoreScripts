local CustomForms = script:FindFirstAncestor("CustomForms")
local parent = CustomForms.Parent

local SduiInputDataUpdates = require(parent.SduiSharedUtilities).SduiInputDataUpdates
local tutils = require(parent.tutils)
local FFlagCustomFormFindFeedEntryForms = require(parent.SharedFlags).FFlagCustomFormFindFeedEntryForms

local function isFormData(p, form_id: string): boolean -- 4 equivalent calls inferred from this helper
	local form_definition = if type(p) == "table" then p.form_definition else nil
	return type(form_definition) == "table" and form_definition.form_id == form_id
end

local function isForm(p, form_id: string) -- 3 equivalent calls inferred from this helper
	return isFormData(p.custom_form, form_id) -- inferred equivalent call
end

local function asTable(p) -- 9 equivalent calls inferred from this helper
	return if type(p) == "table" then p else nil
end

local function feedEntryInputData(input) -- 1 equivalent call inferred from this helper
	local tbl = asTable(input) -- inferred equivalent call
	local tbl2 = asTable(tbl and tbl.input_data) -- inferred equivalent call
	local tbl3 = asTable(tbl2 and tbl2.kind) -- inferred equivalent call
	return asTable(tbl3 and tbl3.value) -- inferred equivalent call
end

local function findFeedForm(p, form_id: string)
	local tbl = asTable(p) -- inferred equivalent call
	if tbl == nil then
		return nil, nil
	end
	for k, v in tbl do
		local feedEntryInputData2 = feedEntryInputData(v) -- inferred equivalent call
		if feedEntryInputData2 and isForm(feedEntryInputData2, form_id) then -- inferred equivalent call
			return k, feedEntryInputData2.custom_form
		end
	end
	return nil, nil
end

local function replaceFeedForm(byFeedForm, form_id: string, callback)
	local feedForm, custom_form = findFeedForm(byFeedForm, form_id)
	if feedForm == nil or custom_form == nil then
		return nil
	end
	local custom_form2 = callback(custom_form)
	if not isFormData(custom_form2, form_id) then -- inferred equivalent call
		return nil
	end

	local clone = table.clone(asTable(byFeedForm[feedForm])) -- inferred equivalent call
	local clone2 = table.clone(asTable(clone.input_data)) -- inferred equivalent call
	local clone3 = table.clone(asTable(clone2.kind)) -- inferred equivalent call
	local clone4 = table.clone(asTable(clone3.value)) -- inferred equivalent call
	clone4.custom_form = custom_form2
	clone3.value = clone4
	clone2.kind = clone3
	clone.input_data = clone2
	local clone5 = table.clone(byFeedForm)
	clone5[feedForm] = clone
	return clone5
end

local function findForm(p: string, form_id: string)
	local inputData = SduiInputDataUpdates.findInputData(p, function(p)
		return isForm(p, form_id) -- inferred equivalent call
	end)
	if inputData then
		return inputData.custom_form
	end
	if FFlagCustomFormFindFeedEntryForms then
		local inputData2 = SduiInputDataUpdates.findInputData(p, function(p)
			return findFeedForm(p.entry_map, form_id) ~= nil
		end)
		if inputData2 then
			local _, custom_form = findFeedForm(inputData2.entry_map, form_id)
			return custom_form
		end
	end
	return nil
end

local function updateForm(p: string, form_id: string, callback)
	if FFlagCustomFormFindFeedEntryForms then
		local form = findForm(p, form_id)
		if form == nil then
			return false
		end
		local result = callback(form)
		if not isFormData(result, form_id) then -- inferred equivalent call
			return false
		end

		if tutils.deepEqual(result, form) then
			return true
		end
		callback = function(_)
			return result
		end
	end
	local result = SduiInputDataUpdates.updateInputDataField(
		p,
		function(p)
			return isForm(p, form_id) -- inferred equivalent call
		end,
		"custom_form",
		function(p)
			local result = callback(p)
			if isFormData(result, form_id) then -- inferred equivalent call
				return result
			end
			return nil
		end
	)
	if not result and FFlagCustomFormFindFeedEntryForms then
		return SduiInputDataUpdates.updateInputDataField(
			p,
			function(p)
				return findFeedForm(p.entry_map, form_id) ~= nil
			end,
			"entry_map",
			function(p)
				return replaceFeedForm(p, form_id, callback)
			end
		)
	end
	return result
end

return {
	isFormData = isFormData,
	findForm = findForm,
	updateForm = updateForm,
}