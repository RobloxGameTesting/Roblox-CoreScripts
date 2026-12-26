local DataHydration = script:FindFirstAncestor("DataHydration")

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local Signals = require(DataHydration.Parent.Signals)

return {
	PreviewSpecStatus = {
		Current = "current",
		OlderCommit = "older_commit",
		Unverified = "unverified",
	},

	PreviewSpecPinned = { Pr = "pr", Hash = "hash" },
}