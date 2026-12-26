local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local Signals = require(parent.Signals)

local getGroupSduiPageConfig = require(Groups.Common.getGroupSduiPageConfig)
local refreshSduiPage = require(Groups.Common.refreshSduiPage)
local sidebarChangeCounts = require(Groups.Common.sidebarChangeCounts)

local function fetchSduiPageOnMount(p, p2, p3: number?, callback)
	local configKey = p.configKey
	local missedWebViewReturn = callback ~= nil and sidebarChangeCounts.missedWebViewReturn(configKey, callback(false))
	if
		missedWebViewReturn
		or sidebarChangeCounts.isOutdated(configKey)
		or SduiSharedUtilities.getSduiApiStore().isInFlight(configKey)
	then
		refreshSduiPage(p, missedWebViewReturn, p2, p3, callback)
	else
		sidebarChangeCounts.fetchCounted(p, p2, false, p3, callback)
	end
end

return fetchSduiPageOnMount