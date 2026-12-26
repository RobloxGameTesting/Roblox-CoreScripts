local CollectionService = game:GetService("CollectionService")

local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local VideoUtils = require(parent.VideoUtils)
local ReadingOrderPosition = VideoUtils.ReadingOrderPosition
local ViewportAutoplayAnchorTileTag = VideoUtils.ViewportAutoplayAnchorTileTag

local FIntLuaAppVideoAutoplayWinnerLineOffsetFromTopBarPx = require(parent.SharedFlags).FIntLuaAppVideoAutoplayWinnerLineOffsetFromTopBarPx

local defineFastInt = game:DefineFastInt("LuaAppVideoAutoplayWinnerLineTieMarginTenthsPx", 5)
local v = defineFastInt / 10

local function getFirstTwoAnchors(ancestor, dx: number)
	local foundGuiObject, minValue
	local v, v2
	for _, guiObject in CollectionService:GetTagged(ViewportAutoplayAnchorTileTag) do
		if not guiObject:IsA("GuiObject") or not guiObject:IsDescendantOf(ancestor) then
			continue
		end
		local absolutePosition = guiObject.AbsolutePosition
		local absoluteSize = guiObject.AbsoluteSize
		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			continue
		end
		local result = ReadingOrderPosition.get(absolutePosition.Y, absolutePosition.X, absoluteSize.Y, dx)
		if minValue == nil or result < minValue then
			v = foundGuiObject
			v2 = minValue
			foundGuiObject = guiObject
			minValue = result
		elseif v2 == nil or result < v2 then
			v = guiObject
			v2 = result
		end
	end
	return foundGuiObject, minValue, v, v2
end

local function createSearchResultsVideoAutoplayWinnerLine()
	local lastDx
	local currentFirstTwoAnchors
	local instance
	local v2

	return function(p, scrollingFrame)
		local dx = math.max(p.max.X - p.min.X, 1)
		local v3 = scrollingFrame:IsA("ScrollingFrame") and scrollingFrame.CanvasPosition.Y == 0
		if not v3 then
			if
				dx == lastDx
				and v2 ~= nil
				and currentFirstTwoAnchors ~= nil
				and currentFirstTwoAnchors:IsDescendantOf(scrollingFrame)
				and (instance == nil or instance:IsDescendantOf(scrollingFrame))
			then
				return v2 - p.min.Y
			end
			return nil
		end

		lastDx, currentFirstTwoAnchors, instance, v2 = nil, nil, nil, nil

		local firstTwoAnchors, minValue, v4, v5 = getFirstTwoAnchors(scrollingFrame, dx)
		if firstTwoAnchors == nil or minValue == nil then
			return nil
		end

		local v6
		if v4 ~= nil and v5 ~= nil and firstTwoAnchors.Parent == v4.Parent then
			v6 = (minValue + v5) / 2 - v
		else
			v6 = math.min(
				firstTwoAnchors.AbsolutePosition.Y + firstTwoAnchors.AbsoluteSize.Y / 2,
				p.min.Y + FIntLuaAppVideoAutoplayWinnerLineOffsetFromTopBarPx
			)
		end

		if v6 > p.max.Y then
			return nil
		end

		lastDx = dx
		currentFirstTwoAnchors = firstTwoAnchors
		instance = v4
		v2 = v6
		return v6 - p.min.Y
	end
end

return createSearchResultsVideoAutoplayWinnerLine