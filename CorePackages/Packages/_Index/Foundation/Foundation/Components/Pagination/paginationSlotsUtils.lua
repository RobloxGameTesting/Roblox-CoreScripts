local Foundation = script:FindFirstAncestor("Foundation")

local PaginationDirection = require(Foundation.Enums.PaginationDirection)

local dict = {
	[PaginationDirection.First] = "first",
	[PaginationDirection.Backward] = "back",
	[PaginationDirection.Forward] = "forward",
	[PaginationDirection.Last] = "last",
}

local function getVisiblePageSlots(p: number, count: number)
	if count <= 7 then
		local result = {}
		for i = 1, count do
			table.insert(result, i)
		end
		return result
	end

	local result = {}

	if p <= 4 then
		for i = 1, 5 do
			table.insert(result, i)
		end
		table.insert(result, "ellipsis")
		table.insert(result, count)
	elseif p >= count - 4 + 1 then
		table.insert(result, 1)
		table.insert(result, "ellipsis")
		for i = count - 4, count do
			table.insert(result, i)
		end
	else
		table.insert(result, 1)
		table.insert(result, "ellipsis")
		for i = p - 1, p + 1 do
			table.insert(result, i)
		end
		table.insert(result, "ellipsis")
		table.insert(result, count)
	end

	return result
end

local function getPageSlotId(pageSlot: number): string -- 1 equivalent call inferred from this helper
	return `page-{pageSlot}`
end

local function getPaginationSelectableSlotOrder(data)
	local paginationSelectableSlotOrder = {}

	if data.hasFirstLastButtons and not data.isFirstDisabled then
		table.insert(paginationSelectableSlotOrder, dict[PaginationDirection.First])
	end

	if not data.isBackDisabled then
		table.insert(paginationSelectableSlotOrder, dict[PaginationDirection.Backward])
	end

	if data.pageSlots then
		for _, pageSlot in data.pageSlots do
			if pageSlot ~= "ellipsis" and pageSlot ~= data.currentPage then
				table.insert(paginationSelectableSlotOrder, getPageSlotId(pageSlot)) -- inferred equivalent call
			end
		end
	end

	if not data.isForwardDisabled then
		table.insert(paginationSelectableSlotOrder, dict[PaginationDirection.Forward])
	end

	if data.hasFirstLastButtons and not data.isLastDisabled then
		table.insert(paginationSelectableSlotOrder, dict[PaginationDirection.Last])
	end

	return paginationSelectableSlotOrder
end

return {
	NAV_SLOT_IDS = dict,
	getPageSlotId = getPageSlotId,
	getPaginationSelectableSlotOrder = getPaginationSelectableSlotOrder,
	getVisiblePageSlots = getVisiblePageSlots,
}