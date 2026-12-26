local Constants = require(script.Parent.Constants)

local defaultBackgroundAssetId = Constants.DEFAULT_BACKGROUND_ASSET_IDS[1]
local defaultBackgroundAssetId2 = Constants.DEFAULT_BACKGROUND_ASSET_IDS[2]

local function getDisplayBackgroundId(p: number?, kind: string)
	if not p or p == -1 then
		return if kind == "dark" then defaultBackgroundAssetId else defaultBackgroundAssetId2
	end
	return p
end

return { getDisplayBackgroundId = getDisplayBackgroundId }