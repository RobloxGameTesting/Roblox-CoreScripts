local Impressions = script:FindFirstAncestor("Impressions")
local parent = Impressions.Parent

local React = require(parent.React)

local function useBatchedImpressions(data)
	local ref = React.useRef({})
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef({})
	local ref4 = React.useRef({})
	local ref5 = React.useRef(0)
	local ref6 = React.useRef(data.onFlush)
	ref6.current = data.onFlush

	local callback = React.useCallback(function()
		if #ref.current == 0 then
			return
		end

		local current = ref6.current
		if not current then
			ref.current = {}
			ref4.current = {}
			return
		end

		local list = {}
		for _, v in ref.current do
			ref3.current[v.key] = true
			table.insert(list, v.item)
		end

		if #list > 0 then
			ref5.current += 1
			current(list, ref5.current)
		end

		ref.current = {}
		ref4.current = {}
	end, {})

	local addImpression = React.useCallback(function(key: string, p: number, p2)
		if not key or not p or ref3.current[key] or ref4.current[key] then
			return
		end

		local mappedItem = data.mapItem(key, p, p2)
		if not mappedItem then
			return
		end

		ref4.current[key] = true
		table.insert(ref.current, {
			key = key,
			item = mappedItem,
		})

		if ref2.current then
			pcall(task.cancel, ref2.current)
		end
		ref2.current = task.delay(data.batchTimeMs * 0.001, callback)
	end, { data.batchTimeMs, data.mapItem, callback })

	React.useEffect(function()
		return function()
			if ref2.current then
				pcall(task.cancel, ref2.current)
			end
			ref2.current = nil
			callback()
		end
	end, { callback })

	return React.useMemo(function()
		return { addImpression = addImpression }
	end, { addImpression })
end

return useBatchedImpressions