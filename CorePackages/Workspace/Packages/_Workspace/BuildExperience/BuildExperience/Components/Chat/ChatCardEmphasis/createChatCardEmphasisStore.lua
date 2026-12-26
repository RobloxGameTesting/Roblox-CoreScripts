local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local ChatCardEmphasisPositionContext = require(script.Parent.ChatCardEmphasisPositionContext)

local function outranks(a, b): boolean
	if a.priority ~= b.priority then
		return a.priority > b.priority
	end
	local position, position2 = a.position, b.position
	if position ~= nil and position2 ~= nil then
		if position.messageOrder ~= position2.messageOrder then
			return position.messageOrder > position2.messageOrder
		end
		if position.segmentOrder ~= position2.segmentOrder then
			return position.segmentOrder > position2.segmentOrder
		end
		return position.childOrder > position2.childOrder
	end
	return a.order > b.order
end

local function createChatCardEmphasisStore()
	local signal, fn = Signals.createSignal({})

	local computed = Signals.createComputed(function(p)
		local foundKey
		local v
		for k, v2 in signal(p) do
			if v == nil or outranks(v2, v) then
				foundKey = k
				v = v2
			end
		end
		return foundKey
	end)

	local function register(key, priority: number, p: number, position)
		local v = {
			priority = priority,
			order = p,
			position = position or { messageOrder = p, segmentOrder = 0, childOrder = 0 },
		}
		fn(function(p)
			local clone = table.clone(p)
			clone[key] = v
			return clone
		end)
	end

	local function unregister(key)
		fn(function(dict)
			if dict[key] == nil then
				return dict
			end
			local clone = table.clone(dict)
			clone[key] = nil
			return clone
		end)
	end

	return {
		register = register,
		unregister = unregister,
		getEmphasizedKey = computed,
	}
end

return createChatCardEmphasisStore