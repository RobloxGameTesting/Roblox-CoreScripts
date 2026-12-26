return function(p, value)
	local text = string.gsub(value or "0", "%p", { ["."] = "_" })
	p.reportCounter(string.format("ExpChatV%sCount", text))
end