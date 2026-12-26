return function(text: string)
	return (string.gsub(text, "%p", {
		["<"] = "&lt;",
		[">"] = "&gt;",
		["&"] = "&amp;",
	}))
end