local count = 0

return function(): string
	count += 1
	return ("MOCK-%d"):format(count)
end