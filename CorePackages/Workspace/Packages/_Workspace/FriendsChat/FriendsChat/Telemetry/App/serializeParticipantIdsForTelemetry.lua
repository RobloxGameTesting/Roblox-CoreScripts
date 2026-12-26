local HttpService = game:GetService("HttpService")

local function serializeParticipantIdsForTelemetry(options, p: number?)
	local list = {}
	local options2 = options or {}
	for _, option in options2 do
		local v = if typeof(option) == "table" then option.id else option
		local number = tonumber(v)
		if number ~= nil and number ~= p then
			table.insert(list, number)
		end
	end

	local success, result = pcall(function()
		return HttpService:JSONEncode(list)
	end)
	return if success then result else "[]"
end

return serializeParticipantIdsForTelemetry