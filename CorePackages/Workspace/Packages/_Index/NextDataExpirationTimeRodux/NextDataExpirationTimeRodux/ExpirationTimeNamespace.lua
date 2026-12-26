local NextDataExpirationTimeRodux = script:FindFirstAncestor("NextDataExpirationTimeRodux")
local parent = NextDataExpirationTimeRodux.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableTopSongsSort = SharedFlags.FFlagEnableTopSongsSort

return {
	GameDetailPage = "GameDetailPage",
	GameDetailPlayability = "GameDetailPlayability",
	GameSortGroup = "GameSortGroup",
	SongDetailPage = FFlagEnableTopSongsSort and "SongDetailPage" or nil,
}