local parent = script.Parent
local Flags = require(parent.Flags)

local parts = string.split(Flags.FoundationImagesWhitelistedIconAssets, ",")
local WhitelistedIconAssets = {}
for _, part in parts do
	WhitelistedIconAssets[part] = true
end

return WhitelistedIconAssets