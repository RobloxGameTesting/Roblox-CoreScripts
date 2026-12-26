local GuiService = game:GetService("GuiService")

local function getShopViewportBounds(vector: Vector2)
	local topbarInset = GuiService.TopbarInset
	local _, bottomRightInset = GuiService:GetGuiInset()

	return {
		min = Vector2.new(0, topbarInset.Max.Y),
		max = Vector2.new(vector.X, vector.Y - bottomRightInset.Y),
	}
end

local function intersectViewPortBounds(shopViewportBounds, scrollClipBounds) -- 1 equivalent call inferred from this helper
	return {
		min = shopViewportBounds.min:Max(scrollClipBounds.min),
		max = shopViewportBounds.max:Min(scrollClipBounds.max),
	}
end

local function getScrollClipBounds(p)
	local scrollingFrame = p
	while scrollingFrame do
		if scrollingFrame:IsA("ScrollingFrame") then
			local absolutePosition = scrollingFrame.AbsolutePosition
			local absoluteSize = scrollingFrame.AbsoluteSize
			return {
				min = absolutePosition,
				max = absolutePosition + absoluteSize,
			}
		end
		scrollingFrame = scrollingFrame.Parent
	end

	return nil
end

local function getShopImpressionsViewportBounds(vector: Vector2, p)
	local shopViewportBounds = getShopViewportBounds(vector)
	if p == nil then
		return shopViewportBounds
	end

	local scrollClipBounds = getScrollClipBounds(p)
	if scrollClipBounds == nil then
		return shopViewportBounds
	end
	return intersectViewPortBounds(shopViewportBounds, scrollClipBounds) -- inferred equivalent call
end

return {
	getShopViewportBounds = getShopViewportBounds,
	getShopImpressionsViewportBounds = getShopImpressionsViewportBounds,
	intersectViewPortBounds = intersectViewPortBounds,
	getScrollClipBounds = getScrollClipBounds,
}