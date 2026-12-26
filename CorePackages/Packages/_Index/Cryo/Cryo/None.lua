local None = newproxy(true)

getmetatable(None).__tostring = function(): string
	return "Cryo.None"
end

return None