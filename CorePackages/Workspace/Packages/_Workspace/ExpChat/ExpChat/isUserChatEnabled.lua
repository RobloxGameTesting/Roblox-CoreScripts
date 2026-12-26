return function(text: string): boolean
	return string.sub(text, 1, 7) == "Enabled" or text == "AllUsers"
end