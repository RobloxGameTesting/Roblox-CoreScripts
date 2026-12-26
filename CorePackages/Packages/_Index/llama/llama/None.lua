local None = newproxy(true)

getmetatable(None).__tostring = function(): string
	return "Llama.None"
end

return None