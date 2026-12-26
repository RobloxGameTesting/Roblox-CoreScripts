local function unreachable(p)
	error(`unhandled tab type: {p}`)
end

return { unreachable = unreachable }