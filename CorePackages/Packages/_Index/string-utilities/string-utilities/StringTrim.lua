local function StringTrim(p, list, p2)
	if not list then
		list = "%s"
	end
	if #list == 0 then
		return p
	end
	if not p2 then
		p2 = {
			left = true,
			right = true,
		}
	end
	local text = p
	if p2.left then
		local start = string.find(text, "[^" .. list .. "]")
		if not start then
			return ""
		end
		text = string.sub(text, start)
	end
	if p2.right then
		local start = string.find(text, "[" .. list .. "]+$")
		if not start then
			return text
		end
		text = string.sub(text, 1, start - 1)
	end
	return text
end

return StringTrim