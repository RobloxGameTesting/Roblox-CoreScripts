local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local function createMomentsShellStackStore()
	local signal, fn = Signals.createSignal({})
	local computed = Signals.createComputed(function(p)
		local result = signal(p)
		return result[#result]
	end)
	local count = 0

	local function pushShell()
		count += 1
		local v = count
		fn(function(p)
			local clone = table.clone(p)
			table.insert(clone, v)
			return clone
		end)

		local function removeShell()
			fn(function(list)
				local index = table.find(list, v)
				if index == nil then
					return list
				end
				local clone = table.clone(list)
				table.remove(clone, index)
				return clone
			end)
		end

		return v, removeShell
	end

	return {
		getTopShellId = computed,
		pushShell = pushShell,
	}
end

return createMomentsShellStackStore