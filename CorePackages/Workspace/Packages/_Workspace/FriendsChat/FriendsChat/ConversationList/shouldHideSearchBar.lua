local function shouldHideSearchBar(data)
	return data.isUnderFriendCountThreshold and not data.hasSearchText and not data.isSearchBoxFocused
end

return shouldHideSearchBar