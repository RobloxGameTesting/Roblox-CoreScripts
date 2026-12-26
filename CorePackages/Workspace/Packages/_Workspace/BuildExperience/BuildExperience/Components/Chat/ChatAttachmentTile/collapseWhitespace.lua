local replacement = {
	[" "] = " ",
	[" "] = " ",
	[" "] = " ",
	[" "] = " ",
	[" "] = " ",
	["　"] = " ",
	["\226\128\168"] = " ",
	["\226\128\169"] = " ",
}

local function collapseWhitespace(text: string)
	local text2 = string.gsub(text, utf8.charpattern, replacement)
	return (string.match(string.gsub(text2, "%s+", " "), "^ ?(.-) ?$"))
end

return collapseWhitespace