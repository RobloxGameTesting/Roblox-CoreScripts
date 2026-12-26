-- 3 of 5 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there; others: computeWindowedRenderLimits, the main chunk

local parent = script.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Error = LuauPolyfill.Error

local HttpService = game:GetService("HttpService")

local VirtualizeUtils = {}
local invariant = require(parent.jsUtils.invariant)

local function elementsThatOverlapOffsets(offsets, itemCount: number, getFrameMetrics)
	local out = {}
	local outLength = 0
	for ii = 1, itemCount do
		local frame = getFrameMetrics(ii)
		local trailingOffset = frame.offset + frame.length
		for kk = 1, #offsets do
			if out[kk] == nil and trailingOffset >= offsets[kk] then
				out[kk] = ii
				outLength += 1
				if kk == #offsets then
					if outLength ~= #offsets then
						invariant(
							outLength == #offsets,
							"bad offsets input, should be in increasing order: %s",
							HttpService:JSONEncode(offsets)
						)
					end

					return out
				end
			end
		end
	end
	return out
end
VirtualizeUtils.elementsThatOverlapOffsets = elementsThatOverlapOffsets

local function newRangeCount(prev, next) -- 1 equivalent call inferred from this helper
	return next.last
		- next.first
		+ 1
		- math.max(0, math.min(next.last, prev.last) + 1 - math.max(next.first, prev.first))
end
VirtualizeUtils.newRangeCount = newRangeCount

function VirtualizeUtils.computeWindowedRenderLimits(p, callback, p2: number, p3: number, prev, callback2, data)
	local itemCount = callback(p)
	if itemCount == 0 then
		return prev
	end
	local offset = data.offset
	local velocity = data.velocity
	local visibleLength = data.visibleLength

	local clampedOffset = math.max(0, offset)
	local sum = clampedOffset + visibleLength
	local product = (p3 - 1) * visibleLength

	local kind = velocity > 1 and "after" or velocity < -1 and "before" or "none"
	local clamped = math.max(0, clampedOffset - 0.5 * product)
	local clamped2 = math.max(0, sum + 0.5 * product)
	local offset2 = callback2(itemCount).offset

	if clamped > offset2 then
		return { first = math.max(1, itemCount - p2), last = itemCount }
	end

	local overscanFirst, first, last, overscanLast = table.unpack(
		elementsThatOverlapOffsets({ clamped, clampedOffset, sum, clamped2 }, itemCount, callback2),
		1,
		4
	)

	if overscanFirst == nil then overscanFirst = 1 end
	if first == nil then first = math.max(1, overscanFirst) end

	if overscanLast == nil then overscanLast = itemCount end
	if last == nil then last = math.min(overscanLast, first + p2 - 1) end

	local visible = { first = first, last = last }
	local rangeCount = newRangeCount(prev, visible) -- inferred equivalent call
	while not (overscanFirst >= first and last >= overscanLast) do
		local flag = rangeCount >= p2
		local flag2 = first <= prev.first or first > prev.last
		local flag3 = overscanFirst < first and (not flag or not flag2)
		local flag4 = last >= prev.last or last < prev.first
		local flag5 = last < overscanLast and (not flag or not flag4)
		if flag and not flag3 and not flag5 then
			break
		end

		if flag3 and (kind ~= "after" or not flag5 or not flag4) then
			if flag2 then
				rangeCount += 1
			end
			first -= 1
		end
		if flag5 and (kind ~= "before" or not flag3 or not flag2) then
			if flag4 then
				rangeCount += 1
			end
			last += 1
		end
	end
	if
		not (
			first <= last
			and first >= 1
			and last <= itemCount
			and overscanFirst <= first
			and last <= overscanLast
			and first <= visible.first
			and last >= visible.last
		)
	then
		error(Error.new("Bad window calculation " .. HttpService:JSONEncode({
			first = first,
			last = last,
			itemCount = itemCount,
			overscanFirst = overscanFirst,
			overscanLast = overscanLast,
			visible = visible,
		})))
	end

	return { first = first, last = last }
end

function VirtualizeUtils.keyExtractor(item, index: number)
	if typeof(item) == "table" and item.key ~= nil then
		return item.key
	end
	if typeof(item) == "table" and item.id ~= nil then
		return item.id
	end
	return tostring(index)
end

return VirtualizeUtils