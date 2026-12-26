local count = 0

return function(): string
	count += 1
	return tostring(count)
end