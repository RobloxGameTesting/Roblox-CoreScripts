local AmpRecourseAction = {
	Unknown = "Unknown",
	ParentConsentRecourse = "ParentConsentRecourse",
	AgeEstimationRecourse = "AgeEstimationRecourse",
	ParentLinkRecourse = "ParentLinkRecourse",
}

local set = {}
for _, key in pairs(AmpRecourseAction) do
	set[key] = true
end

function AmpRecourseAction.fromValue(key: string?): string?
	if key == nil or not set[key] then
		return nil
	end

	return key
end

function AmpRecourseAction.fromValues(items)
	if type(items) ~= "table" then
		return nil
	end

	local ampRecourseActions = {}
	for _, item in items do
		local ampRecourseAction = AmpRecourseAction.fromValue(item)
		if ampRecourseAction == nil then
			return nil
		end
		table.insert(ampRecourseActions, ampRecourseAction)
	end
	return ampRecourseActions
end

return AmpRecourseAction