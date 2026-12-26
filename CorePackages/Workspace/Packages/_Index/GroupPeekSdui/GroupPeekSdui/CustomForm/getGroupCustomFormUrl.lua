local GroupPeekSdui = script:FindFirstAncestor("GroupPeekSdui")
local parent = GroupPeekSdui.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url

local urlBuilder = UrlBuilder.new({
	base = Url.GROUPS_URL,
	path = "v1/groups/{groupId}/forms/{formId}/results",
	query = { cfVertical = "{cfVertical}" },
})
local urlBuilder2 = UrlBuilder.new({
	base = Url.GROUPS_URL,
	path = "v1/groups/{groupId}/forms/{formId}/responses",
})

local function getGroupCustomFormResultsUrl(groupId: string, formId: string, cfVertical: string)
	return urlBuilder({ groupId = groupId, formId = formId, cfVertical = cfVertical })
end

local function getGroupCustomFormResponsesUrl(groupId: string, formId: string)
	return urlBuilder2({ groupId = groupId, formId = formId })
end

return {
	results = getGroupCustomFormResultsUrl,
	responses = getGroupCustomFormResponsesUrl,
}