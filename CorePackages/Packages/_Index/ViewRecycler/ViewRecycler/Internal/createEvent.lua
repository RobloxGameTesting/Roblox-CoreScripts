local function createEvent()
	local list = {}

	return {
		fire = function(...)
			for _, item in list do
				item(...)
			end
		end,

		connect = function(callback)
			local flag = true
			local function fn(...)
				if flag then
					callback(...)
				end
			end
			local clone = table.clone(list)
			table.insert(clone, fn)
			list = clone
			return function()
				flag = false
				local index = table.find(list, fn)
				if index ~= nil then
					local clone = table.clone(list)
					table.remove(clone, index)
					list = clone
				end
			end
		end,
	}
end

return createEvent