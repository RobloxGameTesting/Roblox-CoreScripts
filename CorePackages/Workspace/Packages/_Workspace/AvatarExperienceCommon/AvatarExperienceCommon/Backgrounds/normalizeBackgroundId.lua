local NO_BACKGROUND_ASSET_ID = require(script.Parent.constants).NO_BACKGROUND_ASSET_ID

local function normalizeBackgroundId(p: number?): number?
	return if p == nil or p == NO_BACKGROUND_ASSET_ID then nil else p
end

return normalizeBackgroundId