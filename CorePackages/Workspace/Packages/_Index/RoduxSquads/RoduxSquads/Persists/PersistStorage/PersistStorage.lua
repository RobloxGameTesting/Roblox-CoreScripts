local MemStorageService = game:GetService("MemStorageService")
local HttpService = game:GetService("HttpService")

local PersistStorage = {}
PersistStorage.__index = PersistStorage

function PersistStorage.new(memStorageKey)
	return setmetatable({ memStorageKey = memStorageKey }, PersistStorage)
end

function PersistStorage:getItem()
	local success, result = pcall(function()
		local item = MemStorageService:GetItem(self.memStorageKey)
		if item and item ~= "" then
			return HttpService:JSONDecode(item)
		end
		return nil
	end)
	if success then
		return result
	end
	return nil
end

function PersistStorage:setItem(value: string?)
	local success = pcall(function()
		MemStorageService:SetItem(
			self.memStorageKey,
			if value and value ~= "" then HttpService:JSONEncode(value) else ""
		)
	end)
	return success
end

function PersistStorage:bindAndFire(callback)
	local result = MemStorageService:BindAndFire(self.memStorageKey, function(json)
		local decoded
		if json and json ~= "" then
			decoded = HttpService:JSONDecode(json)
		end

		if callback then
			callback(decoded)
		end
	end)

	return result
end

return PersistStorage