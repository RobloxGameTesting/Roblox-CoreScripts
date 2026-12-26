local GroupPeekSdui = script:FindFirstAncestor("GroupPeekSdui")
local parent = GroupPeekSdui.Parent

local CustomForms = require(parent.CustomForms)

local getGroupCustomFormUrl = require(script.Parent.getGroupCustomFormUrl)
local groupsFetch = require(script.Parent.groupsFetch)
local toCustomFormData = require(script.Parent.toCustomFormData)

local function fetchGroupCustomFormResults(data)
	local results = getGroupCustomFormUrl.results(data.entityId, data.formId, data.cfVertical)
	return groupsFetch(results, "GET"):andThen(function(p)
		return toCustomFormData(data.formId, p.responseBody, data.current)
	end)
end

return fetchGroupCustomFormResults