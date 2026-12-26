local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local defineFastInt = game:DefineFastInt("ProgressLoadingBarMaxWidth", 636)
local defineFastInt2 = game:DefineFastInt("ProgressLoadingBarMargin", 20)
local defineFastInt3 = game:DefineFastInt("ProgressLoadingDisplayOrder", 20)
local FFlagIncreaseLoadingScreenOrder = require(parent.SharedFlags).FFlagIncreaseLoadingScreenOrder
local v = if FFlagIncreaseLoadingScreenOrder then 8 else 7
return {
	PROGRESS_BAR_MAX_WIDTH = defineFastInt,
	PROGRESS_BAR_MARGIN = defineFastInt2,
	DISPLAY_ORDER = defineFastInt3,
	LOADING_SCREEN_DISPLAY_ORDER = v,
	RATING_DISPLAY_ORDER = v + 2,
	LOADING_SCREEN_FADE_OUT_SECONDS = 0.6,
}