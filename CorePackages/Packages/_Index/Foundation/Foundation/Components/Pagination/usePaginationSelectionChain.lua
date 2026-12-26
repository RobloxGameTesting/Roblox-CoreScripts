local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local useRefCache = ReactUtils.useRefCache

local Types = require(Foundation.Components.Types)

local function usePaginationSelectionChain(firstSlotIds, p, callback)
	local refCache = useRefCache()
	local firstSlotId = firstSlotIds[1]

	local getSlotRef = React.useCallback(function(key: string)
		local ref = refCache[key]
		if firstSlotId ~= key or callback == nil then
			return ref
		end

		return function(current)
			ref.current = current
			callback(current)
		end
	end, { firstSlotId, callback, refCache })

	local getSlotBindings = React.useCallback(function(firstSlotId: string)
		local index = table.find(firstSlotIds, firstSlotId)
		if index == nil then
			return {
				ref = refCache[firstSlotId],
				Selectable = false,
			}
		end

		return {
			ref = refCache[firstSlotId],
			Selectable = true,
			NextSelectionLeft = if index > 1 then refCache[firstSlotIds[index - 1]] else nil,
			NextSelectionRight = if index < #firstSlotIds then refCache[firstSlotIds[index + 1]] else nil,
			NextSelectionUp = p and p.NextSelectionUp,
			NextSelectionDown = p and p.NextSelectionDown,
		}
	end, { firstSlotIds, refCache, p })

	return React.useMemo(function()
		return {
			firstSlotId = firstSlotId,
			getSlotBindings = getSlotBindings,
			getSlotRef = getSlotRef,
		}
	end, { firstSlotId, getSlotBindings, getSlotRef })
end

return usePaginationSelectionChain