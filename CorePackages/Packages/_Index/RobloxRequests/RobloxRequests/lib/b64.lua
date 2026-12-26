function enc(text)
	return (text:gsub(".", function(text)
		local text2 = ""
		local result = text:byte()
		for i = 8, 1, -1 do
			text2 ..= result % 2 ^ i - result % 2 ^ (i - 1) > 0 and "1" or "0"
		end
		return text2
	end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(text): string
		if #text < 6 then return "" end
		local sum = 0
		for i = 1, 6 do
			sum += text:sub(i, i) == "1" and 2 ^ (6 - i) or 0
		end
		return ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"):sub(sum + 1, sum + 1)
	end) .. ({ "", "==", "=" })[#text % 3 + 1]
end

function dec(text): string
	text = string.gsub(text, "[^ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=]", "")
	return (text:gsub(".", function(kind)
		if kind == "=" then return "" end
		local text = ""
		local v = ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"):find(kind) - 1
		for i = 6, 1, -1 do
			text ..= v % 2 ^ i - v % 2 ^ (i - 1) > 0 and "1" or "0"
		end
		return text
	end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(text): string
		if #text ~= 8 then return "" end
		local sum = 0
		for i = 1, 8 do
			sum += text:sub(i, i) == "1" and 2 ^ (7 - i) or 0
		end
		return string.char(sum)
	end))
end

function safe_enc(text, p)
	if p == nil then
		p = true
	end

	local text2 = ""
	local texts = {}

	while #text > 0 do
		table.insert(texts, text:sub(1, 204798))
		text = text:sub(204799)
	end

	for i, text3 in ipairs(texts) do
		if p then
			print(("[http] Encoding B64 chunk %s/%s"):format(i, #texts))
		end
		text2 ..= enc(text3)

		wait()
	end

	return text2
end

return {
	encode = safe_enc,
	decode = dec,
}