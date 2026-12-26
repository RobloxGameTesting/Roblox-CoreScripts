-- 6 of 6 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local exports = {}

local invariant = require(srcWorkspace.jsUtils.invariant)

local CellRenderMask = {}
CellRenderMask.__index = CellRenderMask

function CellRenderMask.new(numCells: number)
	local self = (setmetatable({}, CellRenderMask))
	invariant(numCells >= 0, "CellRenderMask must contain a non-negative number os cells")
	self._numCells = numCells
	if numCells == 0 then
		self._regions = {}
	else
		self._regions = { { first = 0, last = numCells - 1, isSpacer = true } }
	end
	return self
end
function CellRenderMask:enumerateRegions()
	return self._regions
end
function CellRenderMask:addCells(cells)
	invariant(
		cells.first >= 0
			and cells.first < self._numCells
			and cells.last >= 0
			and cells.last < self._numCells
			and cells.last >= cells.first,
		"CellRenderMask.addCells called with invalid cell range"
	)
	local firstIntersect, firstIntersectIdx = self:_findRegion(cells.first)
	local lastIntersect, lastIntersectIdx = self:_findRegion(cells.last)

	if firstIntersectIdx == lastIntersectIdx and not firstIntersect.isSpacer then
		return
	end

	local newLeadRegion = {}
	local newTailRegion = {}
	local newMainRegion = Object.assign({}, cells, { isSpacer = false })
	if firstIntersect.first < newMainRegion.first then
		if firstIntersect.isSpacer then
			table.insert(newLeadRegion, {
				first = firstIntersect.first,
				last = newMainRegion.first - 1,
				isSpacer = true,
			})
		else
			newMainRegion.first = firstIntersect.first
		end
	end
	if lastIntersect.last > newMainRegion.last then
		if lastIntersect.isSpacer then
			table.insert(newTailRegion, { first = newMainRegion.last + 1, last = lastIntersect.last, isSpacer = true })
		else
			newMainRegion.last = lastIntersect.last
		end
	end
	local replacementRegions = Array.concat(newLeadRegion, { newMainRegion }, newTailRegion)
	local numRegionsToDelete = lastIntersectIdx - firstIntersectIdx + 1
	Array.splice(self._regions, firstIntersectIdx, numRegionsToDelete, table.unpack(replacementRegions))
end
function CellRenderMask:equals(other)
	return self._numCells == other._numCells
		and #self._regions == #other._regions
		and Array.every(self._regions, function(region, key)
			return region.first == other._regions[key].first
				and region.last == other._regions[key].last
				and region.isSpacer == other._regions[key].isSpacer
		end)
end

function CellRenderMask:_findRegion(cellIdx: number)
	local firstIdx = 1
	local lastIdx = #self._regions
	while firstIdx <= lastIdx do
		local middleIdx = math.floor((firstIdx + lastIdx) / 2)
		local middleRegion = self._regions[middleIdx]
		if cellIdx >= middleRegion.first and cellIdx <= middleRegion.last then
			return middleRegion, middleIdx
		elseif cellIdx < middleRegion.first then
			lastIdx = middleIdx - 1
		elseif middleRegion.last < cellIdx then
			firstIdx = middleIdx + 1
		end
	end
	invariant(false, string.format("A region was not found containing cellIdx %s", tostring(cellIdx)))
	return nil, nil
end
exports.CellRenderMask = CellRenderMask
return exports