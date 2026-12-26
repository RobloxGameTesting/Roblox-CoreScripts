local Workspace = game:GetService("Workspace")

local AnimationAutoplayTuning = require(script.Parent.AnimationAutoplayTuning)
local Types = require(script.Parent.Types)

local carouselMinVisibleFraction = AnimationAutoplayTuning.carouselMinVisibleFraction

local function getVisibleSize(data, items)
	local left, top, right, bottom = data.left, data.top, data.right, data.bottom
	for _, item in items do
		left = math.max(left, item.left)
		top = math.max(top, item.top)
		right = math.min(right, item.right)
		bottom = math.min(bottom, item.bottom)
	end
	return right - left, bottom - top
end

local function boundsOf(absolutePosition: Vector2, size: Vector2) -- 4 equivalent calls inferred from this helper
	return {
		left = absolutePosition.X,
		top = absolutePosition.Y,
		right = absolutePosition.X + size.X,
		bottom = absolutePosition.Y + size.Y,
	}
end

local function inspect(value)
	local result = {}
	local foundScrollingFrame, foundScrollingFrame2
	local instance = value
	while instance do
		if instance:IsA("GuiObject") then
			local v = instance
			if not v.Visible then
				return false, result, nil, nil
			end
			if instance ~= value then
				if instance:IsA("ScrollingFrame") then
					local scrollingFrame = instance
					table.insert(result, boundsOf(scrollingFrame.AbsolutePosition, scrollingFrame.AbsoluteWindowSize)) -- inferred equivalent call
					local scrollingDirection = scrollingFrame.ScrollingDirection
					local absoluteCanvasSize = scrollingFrame.AbsoluteCanvasSize
					local absoluteWindowSize = scrollingFrame.AbsoluteWindowSize
					if
						foundScrollingFrame == nil
						and scrollingDirection ~= Enum.ScrollingDirection.X
						and absoluteCanvasSize.Y > absoluteWindowSize.Y + 1
					then
						foundScrollingFrame = scrollingFrame
					end
					if
						foundScrollingFrame2 == nil
						and scrollingDirection ~= Enum.ScrollingDirection.Y
						and absoluteCanvasSize.X > absoluteWindowSize.X + 1
					then
						foundScrollingFrame2 = scrollingFrame
					end
				elseif v.ClipsDescendants then
					table.insert(result, boundsOf(v.AbsolutePosition, v.AbsoluteSize)) -- inferred equivalent call
				end
			end
		elseif instance:IsA("LayerCollector") and not instance.Enabled then
			return false, result, nil, nil
		end
		instance = instance.Parent
	end
	return true, result, foundScrollingFrame, foundScrollingFrame2
end

local function isTileShown(p)
	if p.Parent == nil then
		return false
	end
	return (inspect(p))
end

local function measureAnimationTiles(guiObjects)
	local currentCamera = Workspace.CurrentCamera
	local vector = if currentCamera then currentCamera.ViewportSize else Vector2.new(1920, 1080)
	local v = { left = 0, top = 0, right = vector.X, bottom = vector.Y }
	local dict = {}
	local count = 0
	local function idOf(key) -- 2 equivalent calls inferred from this helper
		local v = dict[key]
		if v == nil then
			count += 1
			v = count
			dict[key] = v
		end
		return v
	end

	local animationTiles = {}
	for key, guiObject in guiObjects do
		local absoluteSize = guiObject.AbsoluteSize
		if guiObject.Parent == nil or absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			continue
		end
		local absolutePosition = guiObject.AbsolutePosition
		local visibleSize, v2 = getVisibleSize(boundsOf(absolutePosition, absoluteSize), { v }) -- inferred equivalent call
		if v2 <= 0 or visibleSize < absoluteSize.X * carouselMinVisibleFraction then
			continue
		end
		local success, result, foundScrollingFrame, foundScrollingFrame2 = inspect(guiObject)
		if not success then
			continue
		end
		table.insert(result, v)
		local visibleSize2, visibleHeight = getVisibleSize(boundsOf(absolutePosition, absoluteSize), result) -- inferred equivalent call
		if not (visibleHeight <= 0 or visibleSize2 < absoluteSize.X * carouselMinVisibleFraction) then
			table.insert(animationTiles, {
				key = key,
				x = absolutePosition.X,
				y = absolutePosition.Y,
				height = absoluteSize.Y,
				visibleHeight = visibleHeight,
				groupId = if foundScrollingFrame2
					then `carousel:{idOf(foundScrollingFrame2)}` -- inferred equivalent call
					else `grid:{if foundScrollingFrame then idOf(foundScrollingFrame) else 0}`, -- inferred equivalent call
				isCarousel = foundScrollingFrame2 ~= nil,
			})
		end
	end
	return animationTiles
end

return {
	measureAnimationTiles = measureAnimationTiles,
	isTileShown = isTileShown,
	getVisibleSize = getVisibleSize,
}