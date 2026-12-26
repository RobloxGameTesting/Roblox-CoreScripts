local HttpService = game:GetService("HttpService")
local AppStorageService = game:GetService("AppStorageService")

local function getTableAppStorageKey(p)
	local success, result = pcall(function()
		return AppStorageService:GetItem(p)
	end)

	if not success or result == nil then
		return {}
	end

	return HttpService:JSONDecode(result)
end

local function setTableAppStorageKey(p, tableAppStorageKey)
	pcall(function()
		AppStorageService:SetItem(p, tostring(tableAppStorageKey))
		AppStorageService:Flush()
	end)
end

return {
	getTableAppStorageKey = getTableAppStorageKey,
	setTableAppStorageKey = setTableAppStorageKey,
}