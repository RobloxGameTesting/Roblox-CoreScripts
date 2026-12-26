local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local ViewportAutoplayRowSpanAttribute = require(VideoUtils.ViewportAutoplayRowSpanAttribute)
local ViewportAutoplayCellVerticalPaddingAttribute = require(VideoUtils.ViewportAutoplayCellVerticalPaddingAttribute)
local ViewportAutoplayAlignmentTypeAttribute = require(VideoUtils.ViewportAutoplayAlignmentTypeAttribute)
local ViewportAutoplayColSpanAttribute = require(VideoUtils.ViewportAutoplayColSpanAttribute)

local ViewportAutoplayCellHorizontalPaddingAttribute = require(VideoUtils.ViewportAutoplayCellHorizontalPaddingAttribute)
local ViewportAutoplayGridCellTag = require(VideoUtils.ViewportAutoplayGridCellTag)
local ReadingOrderPosition = require(VideoUtils.ReadingOrderPosition)
local alignmentType = require(parent.DiscoveryTypes).GameCollectionItemTypes.AlignmentType

local FFlagLuaAppSduiSearchResultsVideoPreview = require(parent.SharedFlags).FFlagLuaAppSduiSearchResultsVideoPreview

local ViewportAutoplayHelpers = {}

function ViewportAutoplayHelpers.getTileRowSpan(instance): number
	local attribute = instance:GetAttribute(ViewportAutoplayRowSpanAttribute)
	if typeof(attribute) == "number" and attribute > 0 then
		return math.floor(attribute)
	end
	return 1
end

function ViewportAutoplayHelpers.resolveOneByOneHeight(instance, p: number)
	local attribute = instance:GetAttribute(ViewportAutoplayCellVerticalPaddingAttribute)
	if typeof(attribute) ~= "number" or p < 2 then
		return nil
	end
	return (instance.AbsoluteSize.Y - attribute * (p - 1)) / p
end

function ViewportAutoplayHelpers.isTilePinnedLeft(instance): boolean?
	local attribute = instance:GetAttribute(ViewportAutoplayAlignmentTypeAttribute)
	if attribute == alignmentType.LeftPin then
		return true
	elseif attribute == alignmentType.RightPin then
		return false
	end
	return nil
end

function ViewportAutoplayHelpers.getReadingOrderPositions(guiObject, p: number, p2: number, count: number, y: number?)
	local y2 = guiObject.AbsolutePosition.Y
	local y3 = guiObject.AbsoluteSize.Y

	if count <= 1 or y == nil then
		return {
			if FFlagLuaAppSduiSearchResultsVideoPreview then ReadingOrderPosition.get(y2, p, y3, p2) else y2 + p / p2 * y3,
		}
	end

	local ratio = (y3 - y) / (count - 1)

	local v
	if FFlagLuaAppSduiSearchResultsVideoPreview then
		v = ReadingOrderPosition.getOffset(p, y, p2)
	else
		v = p / p2 * y
	end
	local result = table.create(count)
	for i = 0, count - 1 do
		result[i + 1] = y2 + i * ratio + v
	end
	return result
end

function ViewportAutoplayHelpers.findGridCell(p, p2)
	local guiObject = p
	while guiObject and guiObject ~= p2 do
		if guiObject:IsA("GuiObject") and guiObject:HasTag(ViewportAutoplayGridCellTag) then
			return guiObject
		end
		guiObject = guiObject.Parent
	end
	return nil
end

function ViewportAutoplayHelpers.getTopRowReadingOrderPositions(instance, p: number)
	local attribute = instance:GetAttribute(ViewportAutoplayColSpanAttribute)
	local attribute2 = instance:GetAttribute(ViewportAutoplayCellHorizontalPaddingAttribute)
	if typeof(attribute) ~= "number" or attribute < 2 or typeof(attribute2) ~= "number" then
		return nil
	end

	local count = math.floor(attribute)
	local y = instance.AbsoluteSize.Y
	local x = instance.AbsoluteSize.X + attribute2
	local y2 = instance.AbsolutePosition.Y
	local result = table.create(count)
	for i = 0, count - 1 do
		local absoluteX = instance.AbsolutePosition.X + i * x
		result[i + 1] = {
			absoluteX = absoluteX,
			readingOrderPosition = ReadingOrderPosition.get(y2, absoluteX, y, p),
		}
	end
	return result
end

function ViewportAutoplayHelpers.computeRowAnchorOverrides(instances, p: number)
	local rowAnchorOverrides = {}
	for _, instance in instances do
		if ViewportAutoplayHelpers.getTileRowSpan(instance) ~= 2 then
			continue
		end

		local tilePinnedLeft = ViewportAutoplayHelpers.isTilePinnedLeft(instance)
		if tilePinnedLeft == nil then
			continue
		end

		local oneByOneHeight = ViewportAutoplayHelpers.resolveOneByOneHeight(instance, 2)
		if oneByOneHeight == nil then
			continue
		end
		local y = instance.AbsoluteSize.Y - oneByOneHeight
		local y2 = instance.AbsolutePosition.Y
		local y3 = y2 + instance.AbsoluteSize.Y
		local midpointY = (y2 + y3) / 2
		local v = if tilePinnedLeft then y2 else midpointY
		local v2 = if tilePinnedLeft then midpointY else y3
		local rowTop = if tilePinnedLeft then y2 else y2 + y

		local list = {
			{
				instance = instance,
				absoluteX = instance.AbsolutePosition.X,
				rowTop = rowTop,
				naturalOffset = if FFlagLuaAppSduiSearchResultsVideoPreview
					then ReadingOrderPosition.getOffset(instance.AbsolutePosition.X, oneByOneHeight, p)
					else instance.AbsolutePosition.X / p * oneByOneHeight,
			},
		}
		for _, instance2 in instances do
			if instance2 == instance or ViewportAutoplayHelpers.getTileRowSpan(instance2) ~= 1 then
				continue
			end
			local y4 = instance2.AbsolutePosition.Y + instance2.AbsoluteSize.Y / 2
			if y4 >= v and y4 <= v2 then
				table.insert(list, {
					instance = instance2,
					absoluteX = instance2.AbsolutePosition.X,
					rowTop = instance2.AbsolutePosition.Y,
					naturalOffset = if FFlagLuaAppSduiSearchResultsVideoPreview
						then ReadingOrderPosition.getOffset(
							instance2.AbsolutePosition.X,
							instance2.AbsoluteSize.Y,
							p
						)
						else instance2.AbsolutePosition.X / p * instance2.AbsoluteSize.Y,
				})
			end
		end

		table.sort(list, function(a, b)
			return a.absoluteX < b.absoluteX
		end)
		local len = #list
		for i, item in list do
			local key = if tilePinnedLeft then (i - 2) % len + 1 else i % len + 1
			rowAnchorOverrides[item.instance] = item.rowTop + list[key].naturalOffset
		end
	end
	return rowAnchorOverrides
end

return ViewportAutoplayHelpers