local MemStorageService = game:GetService("MemStorageService")

return function(p: string)
	local success, result = pcall(function()
		return MemStorageService:GetItem(p)
	end)

	if success and result and result ~= "" then
		return result
	end

	return nil
end