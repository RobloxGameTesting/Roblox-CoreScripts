local function trim(text: string) -- 2 equivalent calls inferred from this helper
	return (string.match(text, "^%s*(.-)%s*$"))
end

local function parseNotificationTypes(text: string)
	local notificationTypes = {}
	for _, text2 in string.split(text, ",") do
		local match, match2 = string.match(text2, "^([^=]*)=(.*)$")
		local trimmed = trim(match or text2) -- inferred equivalent call
		if trimmed ~= "" then
			local v = if match2 then trim(match2) else "" -- inferred equivalent call
			notificationTypes[trimmed] = {
				chatTarget = if v ~= "" then v else nil,
			}
		end
	end
	return notificationTypes
end

return parseNotificationTypes