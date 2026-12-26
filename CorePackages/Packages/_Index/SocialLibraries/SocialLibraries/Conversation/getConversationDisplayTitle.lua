return function(p)
	if p then
		local title = p.title or p.titleForViewer
		if title then
			local text = tostring(title)
			return string.gsub(text, "\n", "")
		end
	end

	return ""
end