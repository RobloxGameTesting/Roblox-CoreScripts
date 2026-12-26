local HttpService = game:GetService("HttpService")
local AppStorageService = game:GetService("AppStorageService")

local function get()
	local success, item = pcall(AppStorageService.GetItem, AppStorageService, "MomentsLocalStorage")
	if not success or item == "" then
		return {}
	end
	local success2, result = pcall(HttpService.JSONDecode, HttpService, item)
	return if success2 and typeof(result) == "table" then result else {}
end

local function set(value) -- 1 equivalent call inferred from this helper
	pcall(function()
		AppStorageService:SetItem("MomentsLocalStorage", HttpService:JSONEncode(value))
		AppStorageService:Flush()
	end)
end

local function getField(key: string)
	return get()[key]
end

local function setField(key: string, field)
	local value = get()
	value[key] = field
	set(value) -- inferred equivalent call
end

return {
	get = get,
	set = set,
	getField = getField,
	setField = setField,
}