local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local Cryo = require(parent.Cryo)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local function createModeratedItemsStore()
	local signal, fn = createSignal({})
	local dict = {}

	local function getIsModerated(key: string)
		if dict[key] == nil then
			dict[key] = createComputed(function(p)
				return table.find(signal(p), key) ~= nil
			end)
		end
		return dict[key]
	end

	local function markReported(p: string)
		local list = signal(false)
		if not table.find(list, p) then
			fn((Cryo.List.join(list, { p })))
		end
	end

	local function addModeratedItems(items)
		local list = signal(false)
		local list2 = {}
		for _, item in items do
			if not table.find(list, item) then
				table.insert(list2, item)
			end
		end
		if #list2 > 0 then
			fn((Cryo.List.join(list, list2)))
		end
	end

	return {
		getItems = signal,
		getIsModerated = getIsModerated,
		markReported = markReported,
		addModeratedItems = addModeratedItems,
	}
end

return createModeratedItemsStore