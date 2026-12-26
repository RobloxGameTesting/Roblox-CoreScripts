local function lazyMembers(p, items)
	local function load(key: string) -- 2 equivalent calls inferred from this helper
		local result = items[key]()
		rawset(p, key, result)
		return result
	end

	setmetatable(p, {
		__index = function(self, key)
			if items[key] ~= nil then
				return load(key) -- inferred equivalent call
			end

			return nil
		end,
		__iter = function(self)
			for k in items do
				if rawget(self, k) == nil then
					load(k) -- inferred equivalent call
				end
			end
			return next, self
		end,
	})
end

return lazyMembers