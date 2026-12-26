local replacement = {
	["&"] = "&amp;",
	["<"] = "&lt;",
	[">"] = "&gt;",
	['"'] = "&quot;",
	["'"] = "&apos;",
}

local function escape(text: string) -- 4 equivalent calls inferred from this helper
	return (string.gsub(text, "[&<>\"']", replacement))
end

local function findMatchStart(text: string, pattern: string)
	local start = string.find(text, pattern, 1, true)
	local start2 = start
	while start2 ~= nil do
		if start2 == 1 or string.match(string.sub(text, start2 - 1, start2 - 1), "%w") == nil then
			return start2
		end
		start2 = string.find(text, pattern, start2 + 1, true)
	end
	return start
end

local function highlightMatchedText(text: string, text2: string?, color: Color3)
	if text2 == nil or text2 == "" then
		return escape(text) -- inferred equivalent call
	end

	local matchStart = findMatchStart(string.lower(text), string.lower(text2))
	if matchStart == nil then
		return escape(text) -- inferred equivalent call
	end

	local v = matchStart + #text2 - 1
	local text3 = `<font color="#{color:ToHex()}">`

	local function muted(text: string): string -- 2 equivalent calls inferred from this helper
		if text == "" then return "" end

		return `{text3}{escape(text)}</font>` -- inferred equivalent call
	end

	return muted(string.sub(text, 1, matchStart - 1)) .. `<b>{escape(string.sub(text, matchStart, v))}</b>` -- inferred equivalent call
		.. muted(string.sub(text, v + 1)) -- inferred equivalent call
end

return highlightMatchedText