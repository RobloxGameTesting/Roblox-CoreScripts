local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local MeasurementBatcher = {}

function MeasurementBatcher.new(callback, callback2)
	local fn = callback2 or task.defer
	local currentList
	local flag = true

	local function add(p)
		if not flag then
			return
		end
		local list = currentList
		if list == nil then
			list = {}
			currentList = list
			fn(function()
				if flag and currentList == list then
					currentList = nil
					callback(list)
				end
			end)
		end
		table.insert(list, p)
	end

	local function cancelPending() -- 1 equivalent call inferred from this helper
		currentList = nil
	end

	return {
		add = add,
		flush = function()
			local currentList2 = currentList
			if not flag or currentList2 == nil then
				return nil
			end
			currentList = nil
			callback(currentList2)
			return currentList2
		end,
		cancelPending = cancelPending,
		destroy = function()
			flag = false
			cancelPending() -- inferred equivalent call
		end,
	}
end

return MeasurementBatcher