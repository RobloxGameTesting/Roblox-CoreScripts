local function getTryOnItemReducerKey(a: string, b: string): string
	return `{a}-{b}`
end

return getTryOnItemReducerKey