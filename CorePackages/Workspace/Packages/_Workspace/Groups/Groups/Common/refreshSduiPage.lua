local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local Promise = require(parent.Promise)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local Signals = require(parent.Signals)

local getGroupSduiPageConfig = require(Groups.Common.getGroupSduiPageConfig)
local sidebarChangeCounts = require(Groups.Common.sidebarChangeCounts)
local Types = require(Groups.Common.Types)

local function refreshSduiPage(p, flag: boolean?, p2, p3: number?, p4)
	local function read() -- 2 equivalent calls inferred from this helper
		if p2 then
			return sidebarChangeCounts.fetchCounted(p, p2, true, p3, p4)
		end
		return sidebarChangeCounts.fetchRefresh(p, p4)
	end

	local v, v2 = read() -- inferred equivalent call

	if v2 then
		local function readAgainIfOutdated()
			return Promise.defer(function(callback)
				callback(if flag or sidebarChangeCounts.isOutdated(p.configKey) then read() else nil) -- inferred equivalent call
			end)
		end
		v = v:andThen(readAgainIfOutdated, readAgainIfOutdated)
	end
	return v:catch(function() end)
end

return refreshSduiPage