local function getFetchName(a: string, b: string): string
	return `search.{a}.{b}`
end

return getFetchName