local MemStorageService = game:GetService("MemStorageService")
local HttpService = game:GetService("HttpService")

return function(p)
	local functions = {
		persist = function(_, value)
			local success = pcall(function()
				MemStorageService:SetItem(p.storeKey, HttpService:JSONEncode(value))
			end)
			if not success then
				print("PersistenceMiddleware - failed to update the store", p.storeKey)
			end
			return success
		end,
		restore = function()
			local success, result = pcall(function()
				local item = MemStorageService:GetItem(p.storeKey)
				if item and item ~= "" then
					return HttpService:JSONDecode(item)
				end
				return nil
			end)
			if success then
				return result
			end
			return nil
		end,
		clean = function()
			local success = pcall(function()
				MemStorageService:SetItem(p.storeKey, "")
			end)
			if not success then
				print("PersistenceMiddleware - failed to clean the store", p.storeKey)
			end
			return success
		end,
	}

	function functions.getMiddleware(_)
		return function(callback, p)
			p.changed:connect(function(value, _)
				functions.persist(p, value)
			end)
			return function(p)
				return callback(p)
			end
		end
	end

	return functions
end