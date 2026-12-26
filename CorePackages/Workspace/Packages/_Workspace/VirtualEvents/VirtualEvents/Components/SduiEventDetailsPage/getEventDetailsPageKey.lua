local VirtualEvents = script:FindFirstAncestor("VirtualEvents")
local parent = VirtualEvents.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage

local function getEventDetailsPageKey(p: string?)
	if p == nil then
		return AppPage.EventDetails .. "-Unknown"
	end
	return AppPage.EventDetails .. "-" .. p
end

return getEventDetailsPageKey