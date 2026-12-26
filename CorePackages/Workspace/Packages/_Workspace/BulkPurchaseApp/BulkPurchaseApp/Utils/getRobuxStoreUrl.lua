local ContentProvider = game:GetService("ContentProvider")

local text = string.gsub(ContentProvider.BaseUrl:lower(), "/m.", "/www.")
local function getRobuxStoreUrl(): string
	return ("%sUpgrades/Robux.aspx"):format(text)
end

return getRobuxStoreUrl