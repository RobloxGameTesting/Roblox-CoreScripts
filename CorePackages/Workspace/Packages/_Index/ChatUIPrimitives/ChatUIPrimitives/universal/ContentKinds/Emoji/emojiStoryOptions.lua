local dict = {
	["grinning-face"] = "😀",
	["waving-hand"] = "👋",
	["thumbs-up"] = "👍",
	["party-popper"] = "🎉",
}

return {
	names = { "grinning-face", "waving-hand", "thumbs-up", "party-popper" },
	unicodeOf = function(key: string)
		return dict[key]
	end,
}