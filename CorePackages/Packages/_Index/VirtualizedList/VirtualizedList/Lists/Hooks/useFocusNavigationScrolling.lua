local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local FlatList = require(script.Parent.Parent.FlatList)

local function useFocusNavigationScrolling(object)
	local cellRendererKey = if object.cellRendererKey then object.cellRendererKey else "CellRendererView"
	local initialIndex = if object.initialIndex then object.initialIndex else 1
	local listRef = object.listRef
	local onSelectedIndexChanged = object.onSelectedIndexChanged
	local viewOffset = object.viewOffset
	local animated = object.animated == nil or object.animated
	local ref = React.useRef(initialIndex)
	local data = object.data

	local callback = React.useCallback(function(p)
		local offset = p.index * p.averageItemLength
		if listRef and listRef.current then
			listRef.current:scrollToOffset({ offset = offset })
		else
			warn(
				"Animated scrolling failed, the ref to the ScrollView is nil.This could indicate that you are selecting focus before the ScrollView has mounted."
			)
		end
	end, { listRef })

	local callback2 = React.useCallback(function(ancestor, _, _, instance)
		if instance and instance:IsDescendantOf(ancestor) then
			local firstAncestor = instance:FindFirstAncestor(cellRendererKey)
			if not firstAncestor or not firstAncestor.LayoutOrder then
				return nil
			end

			if
				firstAncestor.LayoutOrder == ref.current
				or firstAncestor.LayoutOrder > #data
				or firstAncestor.LayoutOrder < 1
			then
				return nil
			end

			ref.current = firstAncestor.LayoutOrder

			if onSelectedIndexChanged then
				onSelectedIndexChanged(ref.current)
			end

			if not listRef or not listRef.current then
				return nil
			end

			listRef.current:scrollToIndex({
				index = ref.current,
				animated = animated,
				viewOffset = viewOffset,
			})
		end
		return nil
	end, { listRef, ref, cellRendererKey, onSelectedIndexChanged, animated, viewOffset, data })

	return callback2, callback
end

return useFocusNavigationScrolling