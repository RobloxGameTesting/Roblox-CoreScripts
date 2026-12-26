local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Signals = require(parent.Signals)

local createBugBashReportStore = require(script.createBugBashReportStore)

return Signals.createComputed(function()
	return createBugBashReportStore()
end)