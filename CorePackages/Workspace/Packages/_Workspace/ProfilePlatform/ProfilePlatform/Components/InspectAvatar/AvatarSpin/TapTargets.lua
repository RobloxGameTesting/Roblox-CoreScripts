local CalloutLayout = require(script.Parent.CalloutLayout)
local ItemAnchors = require(script.Parent.ItemAnchors)
local ItemVisibility = require(script.Parent.ItemVisibility)
local PinSeparation = require(script.Parent.PinSeparation)
local ViewportProjection = require(script.Parent.ViewportProjection)

local function coversPart(anchor, instance, position: Vector3): boolean -- 1 equivalent call inferred from this helper
	local covers = anchor.covers
	local flag = anchor.part == instance
		or covers ~= nil and covers[instance.Name] == true and instance.Parent == anchor.part.Parent
	if not flag then
		return false
	end
	return not anchor.frontOnly or instance.CFrame:PointToObjectSpace(position).Z <= 0
end

local TapTargets = { PIN_HIT_SIZE = 28 }

function TapTargets.isOverPinOrCard(vector: Vector2, items, items2): boolean
	for _, item in items do
		if
			vector.X >= item.x
			and vector.X <= item.x + item.width
			and vector.Y >= item.y
			and vector.Y <= item.y + item.height
		then
			return true
		end
	end
	local halfPIN_HIT_SIZE = TapTargets.PIN_HIT_SIZE / 2

	for _, item in items2 do
		if
			item.opacity > 0
			and math.abs(vector.X - item.position.X) <= halfPIN_HIT_SIZE
			and math.abs(vector.Y - item.position.Y) <= halfPIN_HIT_SIZE
		then
			return true
		end
	end
	return false
end

function TapTargets.findTappedItem(data, items, vector2: Vector2, byItemId)
	local absoluteSize = data.viewportFrame.AbsoluteSize
	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return nil
	end
	local camera = data.camera
	local viewportToRay = ViewportProjection.viewportToRay(camera.CFrame, camera.FieldOfView, absoluteSize, vector2)
	local raycastParams = ItemVisibility.visibleCharacterParams(data.worldModel, data.character)
	local raycastResult = data.worldModel:Raycast(camera.CFrame.Position, viewportToRay * 200, raycastParams)
	if not raycastResult then
		return nil
	end
	local instance = raycastResult.Instance

	local function isPinShown(itemId: string): boolean -- 2 equivalent calls inferred from this helper
		local v = if byItemId then byItemId[itemId] else nil
		return v ~= nil and v.opacity > 0
	end

	local itemId
	local maxValue = 0
	for _, item in items do
		for _, anchor in item.anchors do
			local target = anchor.target
			local v = 0
			if target ~= anchor.part and (instance == target or instance:IsDescendantOf(target)) then
				v = 3
			elseif instance:IsA("BasePart") and coversPart(anchor, instance, raycastResult.Position) then -- inferred equivalent call
				local v2 = target:IsA("Accessory") and anchor.part.Name ~= "Head"
				v = if v2 then 2 else 1
			end
			local v2 = v > 0
				and v == maxValue
				and isPinShown(item.itemId) -- inferred equivalent call
				and not (itemId ~= nil and isPinShown(itemId)) -- inferred equivalent call
			if v > maxValue or v2 then
				itemId = item.itemId
				maxValue = v
			end
		end
	end
	return itemId
end

return TapTargets