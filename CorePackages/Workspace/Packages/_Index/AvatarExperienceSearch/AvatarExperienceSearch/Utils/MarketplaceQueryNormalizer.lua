local items = {
	{ 9, 13 },
	{ 32, 32 },
	{ 133, 133 },
	{ 160, 160 },
	{ 5760, 5760 },
	{ 8192, 8202 },
	{ 8232, 8233 },
	{ 8239, 8239 },
	{ 8287, 8287 },
	{ 12288, 12288 },
}

local list = {
	{ 65, 90, 32 },
	{ 192, 214, 32 },
	{ 216, 222, 32 },
	{ 902, 902, 38 },
	{ 904, 906, 37 },
	{ 908, 908, 64 },
	{ 910, 911, 63 },
	{ 913, 929, 32 },
	{ 931, 939, 32 },
	{ 962, 962, 1 },
	{ 1024, 1039, 80 },
	{ 1040, 1071, 32 },
	{ 1168, 1168, 1 },
}

local items2 = {
	{ 34, 34 },
	{ 39, 41 },
	{ 42, 42 },
	{ 60, 60 },
	{ 62, 62 },
	{ 91, 91 },
	{ 93, 93 },
	{ 95, 95 },
	{ 96, 96 },
	{ 123, 123 },
	{ 124, 124 },
	{ 125, 125 },
	{ 126, 126 },
	{ 8216, 8217 },
	{ 8220, 8221 },
}

local items3 = {
	{ 0, 8 },
	{ 14, 31 },
	{ 127, 132 },
	{ 134, 159 },
	{ 173, 173 },
	{ 1536, 1541 },
	{ 1564, 1564 },
	{ 1757, 1757 },
	{ 1807, 1807 },
	{ 6158, 6158 },
	{ 8203, 8207 },
	{ 8234, 8238 },
	{ 8288, 8292 },
	{ 8294, 8303 },
	{ 65279, 65279 },
	{ 65529, 65531 },
}

local items4 = {
	{ 48, 57 },
	{ 97, 122 },
	{ 192, 214 },
	{ 216, 246 },
	{ 248, 591 },
	{ 880, 884 },
	{ 886, 887 },
	{ 890, 893 },
	{ 895, 895 },
	{ 902, 902 },
	{ 904, 906 },
	{ 908, 908 },
	{ 910, 929 },
	{ 931, 1013 },
	{ 1015, 1023 },
	{ 1024, 1153 },
	{ 1162, 1327 },
	{ 1568, 1610 },
	{ 1632, 1641 },
	{ 1646, 1647 },
	{ 1649, 1747 },
	{ 1749, 1749 },
	{ 1765, 1766 },
	{ 1774, 1788 },
	{ 1791, 1791 },
	{ 1872, 1919 },
	{ 2208, 2249 },
	{ 3585, 3632 },
	{ 3634, 3635 },
	{ 3648, 3654 },
	{ 3664, 3673 },
	{ 4352, 4607 },
	{ 7680, 7935 },
	{ 12353, 12438 },
	{ 12445, 12447 },
	{ 12449, 12538 },
	{ 12540, 12543 },
	{ 12593, 12686 },
	{ 12784, 12799 },
	{ 13312, 19903 },
	{ 19968, 40959 },
	{ 44032, 55203 },
	{ 63744, 64109 },
	{ 64112, 64217 },
	{ 65382, 65470 },
	{ 65474, 65479 },
	{ 65482, 65487 },
	{ 65490, 65495 },
	{ 65498, 65500 },
	{ 1328, 1423 },
	{ 1488, 1522 },
	{ 2304, 3455 },
	{ 3712, 3839 },
	{ 4096, 4255 },
	{ 4256, 4351 },
	{ 4608, 4991 },
	{ 6016, 6143 },
	{ 131072, 173791 },
	{ 173824, 177983 },
	{ 177984, 178207 },
	{ 178208, 183983 },
	{ 183984, 191471 },
	{ 196608, 201551 },
	{ 201552, 205743 },
}

local function inRanges(p: number, items): boolean -- 6 equivalent calls inferred from this helper
	for _, item in items do
		if p >= item[1] and p <= item[2] then
			return true
		end
	end
	return false
end

local function fold(p: number)
	if p >= 65281 and p <= 65374 then
		p -= 65248
	end
	for _, item in list do
		if p >= item[1] and p <= item[2] then
			return p + item[3]
		end
	end
	return p
end

local function codepointsOf(text: string) -- 1 equivalent call inferred from this helper
	local codes = {}
	for _, code in utf8.codes(text) do
		table.insert(codes, code)
	end
	return codes
end

local function fromCodepoints(list): string
	local list2 = table.create(#list)
	for k, item in list do
		list2[k] = utf8.char(item)
	end
	return table.concat(list2)
end

local function collapseWhitespace(items5)
	local result = {}
	local flag = false
	for _, item in items5 do
		if inRanges(item, items) then -- inferred equivalent call
			flag = #result > 0
		else
			if flag then
				table.insert(result, 32)
				flag = false
			end
			table.insert(result, item)
		end
	end
	return result
end

local function sameCodepoints(trimmedDecorativeBoundaries, list): boolean -- 1 equivalent call inferred from this helper
	if #trimmedDecorativeBoundaries ~= #list then
		return false
	end
	for k, trimmedDecorativeBoundary in trimmedDecorativeBoundaries do
		if trimmedDecorativeBoundary ~= list[k] then
			return false
		end
	end
	return true
end

local function trimDecorativeBoundaries(list)
	local i = 1
	local count = #list
	while i <= count and inRanges(list[i], items2) do -- inferred equivalent call
		i += 1
	end
	while i <= count and inRanges(list[count], items2) do -- inferred equivalent call
		count -= 1
	end
	return collapseWhitespace(table.move(list, i, count, 1, {}))
end

local function normalizeQueryWhitespace(value: string?)
	if value == nil or utf8.len(value) == nil then
		return nil
	end
	return fromCodepoints(collapseWhitespace(codepointsOf(value))) -- inferred equivalent call
end

local function canonicalizeMarketplaceQuery(text: string?)
	if text == nil or utf8.len(text) == nil then
		return nil
	end

	local list = {}
	local flag = false
	for _, code in utf8.codes(text) do
		code = fold(code)
		if inRanges(code, items) then -- inferred equivalent call
			flag = #list > 0
		elseif not inRanges(code, items3) then -- inferred equivalent call
			if flag then
				table.insert(list, 32)
				flag = false
			end
			table.insert(list, code)
		end
	end

	local trimmedDecorativeBoundaries = trimDecorativeBoundaries(list)
	while not sameCodepoints(trimmedDecorativeBoundaries, list) do -- inferred equivalent call
		list = trimmedDecorativeBoundaries
		trimmedDecorativeBoundaries = trimDecorativeBoundaries(list)
	end

	for _, item in list do
		if inRanges(item, items4) then -- inferred equivalent call
			return fromCodepoints(list)
		end
	end
	return nil
end

return {
	specVersion = "marketplace-query-v2",
	normalizeQueryWhitespace = normalizeQueryWhitespace,
	canonicalizeMarketplaceQuery = canonicalizeMarketplaceQuery,
}