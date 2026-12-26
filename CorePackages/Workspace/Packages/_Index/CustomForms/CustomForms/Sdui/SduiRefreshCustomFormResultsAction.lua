local CustomForms = script:FindFirstAncestor("CustomForms")
local parent = CustomForms.Parent

local Promise = require(parent.Promise)
local SduiCoreSystem = require(parent.SduiCoreSystem)

local customFormEntry = require(CustomForms.Sdui.customFormEntry)
local getSduiCustomFormVerticalRegistry = require(CustomForms.Sdui.getSduiCustomFormVerticalRegistry)

local function isId(value): boolean -- 4 equivalent calls inferred from this helper
	return type(value) == "string" and value ~= ""
end

local function SduiRefreshCustomFormResultsAction(p, _, p2)
	local actionParams = if p then p.actionParams else nil
	local entityId = if actionParams then actionParams.entityId else nil
	local formId = if actionParams then actionParams.formId else nil
	local cfVertical = if actionParams then actionParams.cfVertical else nil
	local configKey = p2.configKey
	if not (isId(entityId) and isId(formId) and isId(cfVertical) and isId(configKey)) then -- inferred equivalent call
		return Promise.resolve(nil)
	end

	assert(configKey, "checked above")

	local vertical = getSduiCustomFormVerticalRegistry().getVertical(cfVertical)
	local fetchResults = if vertical then vertical.fetchResults else nil
	if not fetchResults then
		return Promise.resolve(nil)
	end

	local form = customFormEntry.findForm(configKey, formId)

	if form == nil then
		return Promise.resolve(nil)
	end

	return Promise.try(fetchResults, {
		entityId = entityId,
		formId = formId,
		cfVertical = cfVertical,
		current = form,
	}):andThen(function(p)
		if p == nil then
			return nil
		end
		local result = customFormEntry.updateForm(configKey, formId, function()
			return p
		end)

		if not result then
			return Promise.reject(`Fresh data for form {formId} doesn't match its entry under {configKey}`)
		end
		return nil
	end)
end

return SduiRefreshCustomFormResultsAction