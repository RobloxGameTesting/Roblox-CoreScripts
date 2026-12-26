local Moments = script:FindFirstAncestor("Moments")

local escapeRichText = require(Moments.Utils.escapeRichText)

local function truncateCommentText(text: string, p: string, p2: number, callback)
	if callback(escapeRichText(text)) <= p2 then
		return nil
	end

	local lasts = {}
	for _, last in utf8.graphemes(text) do
		table.insert(lasts, last)
	end

	local function candidate(key: number) -- 2 equivalent calls inferred from this helper
		local text2 = if key > 0 then string.sub(text, 1, lasts[key]) else ""
		return escapeRichText((string.gsub(text2, "%s+$", ""))) .. p
	end

	local v, v2 = 0, #lasts - 1
	while v < v2 do
		local v3 = (v + v2 + 1) // 2
		if callback(candidate(v3)) <= p2 then -- inferred equivalent call
			v = v3
		else
			v2 = v3 - 1
		end
	end

	return candidate(v) -- inferred equivalent call
end

return truncateCommentText