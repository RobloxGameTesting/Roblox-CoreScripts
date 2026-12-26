local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Signals = require(parent.Signals)

local function createBugBashReportStore()
	local signal, fn = Signals.createSignal(false)

	return {
		getIsOpen = signal,
		open = function()
			fn(true)
		end,
		close = function()
			fn(false)
		end,
	}
end

return createBugBashReportStore