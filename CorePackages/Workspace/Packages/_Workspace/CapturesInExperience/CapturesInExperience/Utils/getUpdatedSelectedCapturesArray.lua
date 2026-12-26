function getUpdatedSelectedCapturesArray(list, updatedSelectedCapture)
	local updatedSelectedCaptures = {}
	local flag = false
	for _, updatedSelectedCapture2 in ipairs(list) do
		if updatedSelectedCapture2 == updatedSelectedCapture then
			flag = true
		else
			table.insert(updatedSelectedCaptures, updatedSelectedCapture2)
		end
	end
	if not flag then
		table.insert(updatedSelectedCaptures, updatedSelectedCapture)
	end
	return updatedSelectedCaptures
end

return getUpdatedSelectedCapturesArray