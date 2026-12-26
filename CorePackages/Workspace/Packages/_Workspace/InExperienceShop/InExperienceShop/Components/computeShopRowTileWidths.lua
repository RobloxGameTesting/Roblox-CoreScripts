local function computeShopRowTileWidths(p: number, p2: number, p3: number, flag: boolean)
	if p <= 0 or p3 <= 0 then
		return {
			shopWidth = 0,
			featuredRobuxWidth = if flag then 0 else nil,
		}
	end

	local shopWidth = (p - (p3 - 1) * p2) / p3

	return {
		shopWidth = shopWidth,
		featuredRobuxWidth = if flag then shopWidth * 2 + p2 else nil,
	}
end

local function computeRobuxPackageMediaHeightScale(p: number, p2: number): number
	if p <= 0 then
		return 0.425
	end

	local sum = p * 2 + p2
	if sum <= 0 then
		return 0.425
	end

	return p * 0.85 / sum
end

return {
	SHOP_ITEM_MEDIA_HEIGHT_SCALE = 0.85,
	MEDIA_HEIGHT_SCALE_FALLBACK = 0.425,
	computeShopRowTileWidths = computeShopRowTileWidths,
	computeRobuxPackageMediaHeightScale = computeRobuxPackageMediaHeightScale,
}