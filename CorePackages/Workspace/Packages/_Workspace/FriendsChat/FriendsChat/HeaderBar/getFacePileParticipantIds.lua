local function getFacePileParticipantIds(list, value: number)
	if #list <= 1 then
		return { value }
	end

	local result = {}
	for _, item in list do
		if item ~= value then
			table.insert(result, item)
		end
	end

	if #result == 0 then
		return { value }
	end

	return result
end

return getFacePileParticipantIds