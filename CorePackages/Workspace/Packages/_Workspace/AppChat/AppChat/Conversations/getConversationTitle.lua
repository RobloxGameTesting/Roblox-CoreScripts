return function(p)
	if p then
		local title = p.title or p.titleForViewer
		if title then
			local text = string.gsub(tostring(title), "\n", "")
			return text
		end
	end

	return ""
end