return function(options, kind)
	local options2 = options or {}
	if (kind == "POST" or kind == "PATCH") and not options2["Content-Type"] then
		options2["Content-Type"] = "application/json"
	end

	return options2
end