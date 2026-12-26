local GroupPeekSdui = script:FindFirstAncestor("GroupPeekSdui")
local parent = GroupPeekSdui.Parent

local HttpService = game:GetService("HttpService")
local Http = require(parent.Http)
local Promise = require(parent.Promise)
local CustomForms = require(parent.CustomForms)

local getGroupCustomFormUrl = require(script.Parent.getGroupCustomFormUrl)
local groupsFetch = require(script.Parent.groupsFetch)

local function submitGroupCustomFormResponse(data)
	local values = {}
	for _, answer in data.answers do
		values[answer.fieldId] = if answer.fieldType == "Radio"
			then { choiceOptionId = answer.optionIds[1] }
			else { multiChoiceOptionIds = answer.optionIds }
	end

	return groupsFetch(getGroupCustomFormUrl.responses(data.entityId, data.formId), "POST", {
		postBody = HttpService:JSONEncode({
			responseSpecs = { values = values },
			cfVertical = data.cfVertical,
		}),
	}):andThen(function()
		return nil
	end, function(err)
		if type(err) == "table" and err.StatusCode == Http.StatusCodes.CONFLICT then
			return nil
		end
		return Promise.reject(err)
	end)
end

return submitGroupCustomFormResponse