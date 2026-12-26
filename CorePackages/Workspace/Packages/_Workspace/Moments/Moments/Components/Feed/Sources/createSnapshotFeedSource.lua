local Moments = script:FindFirstAncestor("Moments")

local FeedTypes = require(Moments.Components.Feed.FeedTypes)

local function createSnapshotFeedSource(p, options)
	local options2 = options or {}

	local clone = table.clone(p)

	return {
		fetchAsync = function(_)
			return {
				items = table.clone(clone),
				nextCursor = nil,
			}
		end,
		id = options2.id or "snapshot",
		recommendationSource = options2.recommendationSource,
	}
end

return createSnapshotFeedSource