return function(text: string): string
	return (text:gsub("[%s]+$", ""))
end