game:DefineFastString("PCGDKFilteredNotificationTypes", "ExperienceInvitation,SquadExperienceInvitation")

return function()
	local pcgdkFilteredNotificationTypes = game:GetFastString("PCGDKFilteredNotificationTypes")
	if pcgdkFilteredNotificationTypes == "" then
		return {}
	end

	local result = {}
	local parts = string.split(pcgdkFilteredNotificationTypes, ",")
	for _, part in ipairs(parts) do
		local match = part:match("^%s*(.-)%s*$")
		if match ~= "" then
			result[match] = true
		end
	end

	return result
end