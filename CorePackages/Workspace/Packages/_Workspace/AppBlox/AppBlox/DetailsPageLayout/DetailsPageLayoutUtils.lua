local function computeContentTopOffset(x: number, fullBleedAspectRatio: number, headerBarHeight: number): number -- 2 equivalent calls inferred from this helper
	if x <= 0 then
		return 0
	end
	return math.max(0, x / fullBleedAspectRatio - headerBarHeight)
end

local function computeInitialScrollY(
	x: number,
	fullBleedAspectRatio: number,
	headerBarHeight: number,
	fullBleedOverlapOffset: number
): number -- 1 equivalent call inferred from this helper
	local contentTopOffset = computeContentTopOffset(x, fullBleedAspectRatio, headerBarHeight) -- inferred equivalent call
	return math.max(0, contentTopOffset - fullBleedOverlapOffset)
end

local function getNoBannerFadeParams(x: number): number
	return math.max(60, x * 1.5)
end

local function shouldShowStickyBar(p: number, p2: number, p3: number, p4: number): boolean
	local flag = p >= p3 + p4
	return p > p2 or flag
end

local function computeCanvasPaddingTop(
	contentTopOffset: number,
	hasFullBleed: boolean,
	fullBleedOverlapOffset: number,
	headerBarHeight: number
) -- 1 equivalent call inferred from this helper
	local fullBleedOverlapOffset2 = if hasFullBleed then fullBleedOverlapOffset else 0
	local canvasPaddingTop = math.max(0, contentTopOffset - fullBleedOverlapOffset2)
	if canvasPaddingTop == 0 then
		canvasPaddingTop = headerBarHeight
	end
	return canvasPaddingTop
end

local function getHeaderFadeParams(p: number, p2: number, duration: number): (number, number)
	local clamped = math.max(0, p - duration)

	local v
	if p2 > 0 and p2 < p then
		v = math.max(1, p2 - clamped)
	else
		v = math.max(1, (p - clamped) / 3)
	end

	return clamped, v
end

local function computeInitialScrollYForSize(vector: Vector2, data): number
	local fullBleedAspectRatio = data.fullBleedAspectRatio
	local headerBarHeight = data.headerBarHeight
	local fullBleedOverlapOffset = data.fullBleedOverlapOffset
	local hasFullBleed = data.hasFullBleed
	local bannerBottomVisiblePercent = data.bannerBottomVisiblePercent

	local ratio = vector.X / fullBleedAspectRatio

	local v
	if bannerBottomVisiblePercent ~= nil then
		v = math.max(0, math.floor(ratio - bannerBottomVisiblePercent * ratio))
	else
		v = computeInitialScrollY(vector.X, fullBleedAspectRatio, headerBarHeight, fullBleedOverlapOffset) -- inferred equivalent call
	end

	local contentTopOffset = computeContentTopOffset(vector.X, fullBleedAspectRatio, headerBarHeight) -- inferred equivalent call
	local canvasPaddingTop = computeCanvasPaddingTop( -- inferred equivalent call
		contentTopOffset,
		hasFullBleed,
		fullBleedOverlapOffset,
		headerBarHeight
	)

	canvasPaddingTop = math.min(canvasPaddingTop, vector.Y * 0.75)
	return math.min(v, math.max(0, canvasPaddingTop - headerBarHeight))
end

return {
	computeContentTopOffset = computeContentTopOffset,
	computeInitialScrollY = computeInitialScrollY,
	computeInitialScrollYForSize = computeInitialScrollYForSize,
	computeCanvasPaddingTop = computeCanvasPaddingTop,
	getNoBannerFadeParams = getNoBannerFadeParams,
	getHeaderFadeParams = getHeaderFadeParams,
	shouldShowStickyBar = shouldShowStickyBar,
}